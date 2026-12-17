# Nokia XG-040G-MD 精简固件（Airoha AN7581）

基于 [naoki66/ImmortalWrt-for-Gemtek-brightspeed](https://github.com/naoki66/ImmortalWrt-for-Gemtek-brightspeed)（Linux 6.18，含完整 Airoha PPE/NPU PPPoE 硬加速、PPE2 IPv6 SMAC 与 DSA FE MAC 修复）构建的 **Nokia XG-040G-MD (UBI)** 极简光猫路由固件，定位：**稳定 PPPoE 拨号 + 2.5G 硬件加速 + IPTV（`rtp2httpd`）+ 主 DNS/DHCP 服务器离线自动接管**。

## 文档

- [XG-PON MBI RX overrun 自动复位补丁说明](docs/pon-mbi-reset.md)
- [主 DNS/DHCP 离线自动接管（`dhcp-failover`）](docs/dhcp-failover.md)

## 硬件与固件特性

| 分类 | 内容 |
| --- | --- |
| 硬件 | Nokia XG-040G-MD（Airoha AN7581 4×A53 / 512MB RAM / 256MB NAND UBI / 1×2.5G + 3×1G） |
| 底层底座 | `naoki66/ImmortalWrt-for-Gemtek-brightspeed` `master`（Linux 6.18，APK 包管理，SquashFS + UBIFS） |
| 默认管理地址 | `192.168.1.1` |
| 硬件加速 | 原生 PPE/NPU PPPoE 上行卸载（`9996`）+ 桥接/组播 L2B（`9995`/`9999-18`）+ PPE2 IPv6 SMAC & DSA FE MAC 范围 & `fw4` 叠层下钻（`PR #132`）+ NPU mailbox 串行化（`9999-44`） |
| PON 驱动与稳定性 | `pbs05/openwrt-pon-drivers` + [#49 补丁](patches/airoha-xpon/0001-xgpon-queue-mac-epoch-reset-on-mbi-rx-overrun-storm.patch)（XG-PON MBI RX overrun 风暴自动 MAC epoch 复位） |
| PON / NPU 界面 | `luci-app-onu`、`luci-app-pon-status`、`luci-app-airoha-npu` |
| IPTV | `luci-app-onu`（按需指定 IPTV 口或单线复用，不浪费 1G 口）+ `luci-app-rtp2httpd` / `rtp2httpd`（零拷贝组播转单播 / RTSP 回看 / M3U / `:7088`） |
| 备 DHCP / DNS | 原生 `dnsmasq-full` + 内置通用探活接管服务 `dhcp-failover`（默认关闭，见 [docs/dhcp-failover.md](docs/dhcp-failover.md)） |
| 硬件监控指标 | 零依赖 `an7581-metrics`（仅监听 LAN `:9100`，采集 SoC 温度 / NPU / PPE / QDMA / Frame Engine PSE·GDM·CDM / SFF-8472 光模块 / MBI 计数） |
| 异地组网 | `easytier`、`luci-app-easytier`（含中文语言包与 `kmod-tun`） |
| 基础运维 | `luci-app-upnp`、`luci-app-ttyd`、`luci-app-arpbind`、`luci-app-firewall`、`luci-theme-argon`、`conntrack`、`tcpdump`、`ethtool-full` |
| 已裁剪 | `dae`、内核 BTF/DebugInfo、`openclash`/`ruby`、`honk`、`mosdns`、`lucky`、`zerotier`、`pushbot`、`pbr`、`ddns`、`samba4`、`diskman`、`sqm` |

> PON 序列号和 LOID/LOID 密码与运营商绑定，本仓库不写任何个人敏感默认值。

## 仓库结构

```text
├── .github/workflows/build-an7581-immortalwrt.yml   # 云编译工作流
├── an7581.config                                    # 基于 naoki66 040.config 裁剪后的最小化配置
├── add-feed-sources.sh                              # 切换 pon_drivers 到 pbs05 并停用无关外部 feed
├── apply-feed-patches.sh                            # 注入 #49 XG-PON MBI 自愈补丁（含 dry-run 强校验）
├── set-firmware-defaults.sh                         # 保持默认 192.168.1.1 并校验脚本权限
├── patches/airoha-xpon/                             # airoha-xpon 驱动补丁
├── files/
│   ├── etc/config/dhcp_failover                     # 主 DNS/DHCP 离线接管配置（出厂关闭）
│   ├── etc/init.d/dhcp-failover                     # procd 服务脚本
│   ├── etc/uci-defaults/99-dhcp-failover            # 首次开机注册服务
│   ├── etc/uci-defaults/99-pon-identity             # OMCI 身份示例默认值
│   └── usr/sbin/dhcp-failover                       # 探活与自动切换守护脚本
└── docs/
```

## 云编译与自动发版

- **定时构建**：每月 1 日北京时间 `08:17`（`cron: "17 0 1 * *"`）自动同步上游编译并创建 GitHub Release（附带本仓库/上游变更日志、补丁清单与 SHA256，保留最近 3 个 Release）。
- **手动触发**：GitHub Actions → **Build ImmortalWrt Firmware (AN7581)** → **Run workflow**（默认开启 Release 发布）。

因已关闭 `CONFIG_KERNEL_DEBUG_INFO_BTF`、改用宿主 LLVM 并裁掉 `dae`/`openclash`/`honk` 等大包，无需从源码编译 LLVM 22。产物为可直接刷机的 `*-nokia_xg-040g-md-ubi-squashfs-sysupgrade.itb`、`immortalwrt-XG-040G-MD.tar.zst` 与 `sha256sums.txt`。
