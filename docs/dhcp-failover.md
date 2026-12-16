# 主 DNS/DHCP 离线自动接管（`dhcp-failover`）

当主网由独立服务器（如内网 NAS `192.168.1.2` 上的 Technitium / AdGuard / DHCP）负责全屋 DNS 与 DHCP 时，光猫平时保持 DHCP 关闭（`ignore=1`），仅在主服务器离线或维护期间自动接管全屋 DHCP 与兜底 DNS，主服务器恢复后自动退回备机。

## 机制说明

- **出厂默认关闭**（`enabled='0'`），确保首次刷机接单机配置时能正常从光猫拿到 `192.168.1.x` 地址。
- 启用后，守护进程 `/usr/sbin/dhcp-failover`（由 `procd` 托管）每 15 秒探测 `primary_host:primary_port`（优先用 `bind-host` 发轻量 DNS 探活，不可用时回退 `nc -z`）：
  - **主节点正常**（启动首次通过，或接管后连续 3 次恢复）：设置 `dhcp.lan.ignore='1'` 并重载 `dnsmasq`，光猫不抢 DHCP。
  - **主节点失联**（连续 3 次探测失败，约 45 秒）：设置 `dhcp.lan.ignore='0'`、将租期设为 `5m` 并重载 `dnsmasq`，光猫自动下发自身作为 DNS + 网关接管全屋。
- 仅在 `standby <-> takeover` 状态真正切换时才写 UCI 并重载 `dnsmasq`，稳态期间**零闪存写入**。

## 启用方式

1. 确认光猫自身的 `dnsmasq` 上游已配置好公共 DNS（如 `223.5.5.5`、`119.29.29.29`），且 LAN 地址池已设置好。
2. 启用探活接管：

```sh
uci set dhcp_failover.main.enabled='1'
uci set dhcp_failover.main.primary_host='192.168.1.2'
uci set dhcp_failover.main.primary_port='53'
uci set dhcp_failover.main.failover_leasetime='5m'
uci commit dhcp_failover
/etc/init.d/dhcp-failover restart
```

## 状态检查

```sh
cat /tmp/dhcp-failover.state
logread -e dhcp-failover
uci get dhcp.lan.ignore
```
