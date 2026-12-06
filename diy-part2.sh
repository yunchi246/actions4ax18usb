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

# Modify default static IP
#sed -i 's/192.168.1.1/192.168.8.1/g' package/base-files/files/bin/config_generate

# Modify default hostname
#sed -i 's/OpenWrt/AX18USB/g' package/base-files/files/bin/config_generate
# ---- 修复 ath11k-firmware 源失效（kvalo 仓库已下线，改用 CodeLinaro 镜像） ----
sed -i 's#https://github.com/kvalo/ath11k-firmware.git#https://git.codelinaro.org/clo/ath-firmware/ath11k-firmware.git#' \
    package/firmware/ath11k-firmware/Makefile 2>/dev/null || true
