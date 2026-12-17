#!/bin/sh
# 阶段: ./scripts/feeds update -a 之前 (工作流步骤 "Load custom feeds", cwd = openwrt/)
# 用途:
#   1) 将 naoki66 默认指向旧版 10/12 仓库的 pon_drivers 切换到 pbs05/openwrt-pon-drivers，
#      以获取最新的 XG-PON/EPON 驱动并兼容 patches/airoha-xpon/ 里的 #49 MBI 自愈补丁；
#   2) 注释掉本精简固件不使用的第三方 feed（honk / pushbot / ac_agent），
#      保留 easytier，减少 feeds update 耗时并避免无关外部仓库抖动影响 CI。
set -eu

[ -f feeds.conf.default ] || {
	echo "::error::找不到 openwrt/feeds.conf.default"
	exit 1
}

# naoki66 仓库根目录自带 feeds.conf，scripts/feeds 会优先读取它并忽略 feeds.conf.default；
# 删掉 feeds.conf 让所有 feed 统一以修改后的 feeds.conf.default 为准。
rm -f feeds.conf

# 1. pon_drivers 指向 pbs05/openwrt-pon-drivers（pin 在已验证通过 #49 dry-run 的最新上游分支）
sed -i 's|^src-git pon_drivers .*|src-git pon_drivers https://github.com/pbs05/openwrt-pon-drivers.git|' feeds.conf.default

grep -q '^src-git pon_drivers https://github.com/pbs05/openwrt-pon-drivers.git$' feeds.conf.default || {
	echo "::error::feeds.conf.default 中未能成功替换 pon_drivers 行"
	grep 'pon_drivers' feeds.conf.default || true
	exit 1
}

# 2. 注释掉精简固件不用的外部 feed（保留 packages / argon / luci / routing / telephony / naoki66_app / pon_drivers / onu_config / easytier）
for feed in honk pushbot ac_agent; do
	sed -i -E "s|^(src-git([^#]* )?${feed} )|# \\1|" feeds.conf.default
done

grep -q '^src-git easytier ' feeds.conf.default || {
	echo "::error::feeds.conf.default 中缺少启用状态的 easytier feed"
	exit 1
}

echo "=== 生效的 feeds.conf.default ==="
grep -E '^src-' feeds.conf.default
