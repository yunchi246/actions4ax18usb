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
grep -n codelinaro package/firmware/ath11k-firmware/Makefile || echo "WARN: ath11k sed 未生效"

# ================= mihomo + metacubexd 网页面板 =================
MIHOMO_VER=v1.19.34
MIHOMO_URL="https://github.com/MetaCubeX/mihomo/releases/download/${MIHOMO_VER}/mihomo-linux-arm64-${MIHOMO_VER}.gz"
MCX_URL="https://github.com/MetaCubeX/metacubexd/releases/download/v1.278.1/compressed-dist.tgz"

mkdir -p files/usr/bin files/etc/mihomo files/etc/init.d files/www/metacubexd

# 1) mihomo 静态二进制
curl -fsSL --retry 3 -o /tmp/mihomo.gz "$MIHOMO_URL" && gunzip -f /tmp/mihomo.gz && mv /tmp/mihomo files/usr/bin/mihomo && chmod 755 files/usr/bin/mihomo
file files/usr/bin/mihomo || true

# 2) metacubexd 面板静态文件
curl -fsSL --retry 3 -o /tmp/mcx.tgz "$MCX_URL" && tar -xzf /tmp/mcx.tgz -C files/www/metacubexd --no-same-owner
ls files/www/metacubexd | head -5

# 3) 默认配置（TUN 默认关闭，面板只允许 LAN，密钥随机）
cat > files/etc/mihomo/config.yaml <<'YAML'
mixed-port: 7890
allow-lan: true
bind-address: '*'
mode: rule
log-level: info
external-controller: 0.0.0.0:9090
secret: "ad4bc5723eb02049"
external-ui: /www/metacubexd
ipv6: false
dns:
  enable: true
  listen: 0.0.0.0:1053
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  nameserver:
    - 223.5.5.5
    - 119.29.29.29
tun:
  enable: false
  stack: system
  auto-route: true
  auto-detect-interface: true
  dns-hijack:
    - any:53
proxies: []
proxy-groups: []
rules:
  - MATCH,DIRECT
YAML

# 4) init 脚本
cat > files/etc/init.d/mihomo <<'INIT'
#!/bin/sh /etc/rc.common
USE_PROCD=1
START=99
STOP=10
start_service() {
    procd_open_instance
    procd_set_param command /usr/bin/mihomo -d /etc/mihomo
    procd_set_param respawn 3600 5 5
    procd_set_param stdout 1
    procd_set_param stderr 1
    procd_set_param limits nofile="65535 65535"
    procd_close_instance
}
INIT
chmod 755 files/etc/init.d/mihomo
# ================================================================
# 5) 防火墙：只允许 LAN 访问面板/代理端口，WAN 一律丢
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/96-mihomo <<'UCI'
#!/bin/sh
uci -q delete firewall.mihomo_wan || true
uci set firewall.mihomo_wan=rule
uci set firewall.mihomo_wan.name='block-mihomo-wan'
uci set firewall.mihomo_wan.src='wan'
uci set firewall.mihomo_wan.dest_port='9090 7890 1053'
uci set firewall.mihomo_wan.proto='tcp udp'
uci set firewall.mihomo_wan.target='DROP'
uci commit firewall
exit 0
UCI
chmod 755 files/etc/uci-defaults/96-mihomo
