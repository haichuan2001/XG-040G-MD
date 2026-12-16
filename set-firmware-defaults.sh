#!/bin/sh
# 阶段: make defconfig 之后、make download 与正式编译之前
#       (工作流步骤 "Load custom config" 末尾, cwd = openwrt/)
# 用途: 校验出厂默认设置（XG-040G-MD 在 naoki66 底座下默认管理 IP 即为 192.168.1.1，此处不再改写）。
set -eu

# 兜底确保 files/ 里的自定义脚本具备可执行权限
for f in \
	files/usr/sbin/dhcp-failover \
	files/etc/init.d/dhcp-failover \
	files/etc/uci-defaults/99-dhcp-failover \
	files/usr/share/an7581-metrics-www/metrics \
	files/etc/init.d/an7581-metrics \
	files/etc/uci-defaults/99-an7581-metrics \
	files/etc/uci-defaults/99-pon-identity; do
	[ -f "$f" ] && chmod +x "$f"
done

echo "[OK] set-firmware-defaults completed (default LAN IP kept at 192.168.1.1)"
