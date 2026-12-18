#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# Modify default IP
sed -i 's/192.168.$((addr_offset++)).1/192.168.111.1/g' package/base-files/files/bin/config_generate
sed -i 's/192\.168\.[0-9]\+\.1/192.168.111.1/g' package/base-files/files/bin/config_generate

echo "Removing official ksmbd packages..."

# 1. 正确卸载 feed 软链接（用目录名，不是子包名）
./scripts/feeds uninstall ksmbd-tools || true
./scripts/feeds uninstall luci-app-ksmbd || true

# 2. 删除 LEDE 主仓库的 autosamba
rm -rf package/lean/autosamba

# 3. 删除 feed 源文件（用户空间工具 + LuCI）
rm -rf feeds/packages/net/ksmbd-tools
rm -rf feeds/luci/applications/luci-app-ksmbd

# 4. 清理可能残留的软链接（feeds uninstall 失败时的补救）
rm -f package/feeds/packages/ksmbd-tools
rm -f package/feeds/luci/luci-app-ksmbd

echo "ksmbd removing completed."

echo "===== verify ksmbd cleanup ====="
ls -ld package/feeds/packages/ksmbd-tools 2>/dev/null && \
    echo "WARNING: ksmbd-tools 软链接残留" || echo "OK: ksmbd-tools 软链接已清除"

ls -ld package/feeds/luci/luci-app-ksmbd 2>/dev/null && \
    echo "WARNING: luci-app-ksmbd 软链接残留" || echo "OK: luci-app-ksmbd 软链接已清除"

ls -ld package/kernel/ksmbd 2>/dev/null && \
    echo "WARNING: ksmbd 内核模块残留" || echo "OK: ksmbd 内核模块已清除"

