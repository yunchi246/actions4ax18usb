# AX18 / ZN-M2 三合一固件（WiFi + USB 存储/NAS + USB 网络共享）

底座：w2xg2022/actions4ax18usb（4.4.60 内核，aarch64）
改动：只动了 .config，未改源码、未改 DTS、未改工作流。

## 本版新增/开启

USB 网络共享（核心）
- CONFIG_PACKAGE_kmod-usb-net=y        （原为 not set → usbnet 核心）
- CONFIG_PACKAGE_kmod-usb-net-rndis=y  （安卓手机 USB 共享）
- CONFIG_PACKAGE_kmod-usb-net-cdc-ether=y （多数随身WiFi）
- CONFIG_PACKAGE_kmod-usb-net-cdc-ncm=y
- CONFIG_PACKAGE_kmod-usb-serial-option=y （4G 模块串口）
- CONFIG_PACKAGE_usb-modeswitch=y      （把 U 盘/光驱模式的 dongle 切成网卡）

常用插件
- luci-app-ddns / luci-app-aria2 / luci-app-filetransfer / luci-app-upnp
- luci-app-wireguard + luci-proto-wireguard + wireguard-tools + kmod-wireguard
- luci-app-zerotier + zerotier

原有保留：ath11k WiFi、usb-storage/uas、samba36、luci-app-samba、ttyd

## 使用方法

1. Fork https://github.com/w2xg2022/actions4ax18usb
2. 用本目录的 .config 覆盖 fork 里的 .config（网页上传或 git push）
3. 仓库 → Actions → Build OpenWrt → Run workflow
4. 约 1–2 小时后，在 Releases 下载：
   - openwrt-ipq60xx-generic-cmiot_ax18-squashfs-nand-factory.ubi  ← 首次刷这个
   - ...-sysupgrade.bin                                              ← 以后升级
5. 断电 → 按住 reset → 上电 10 秒 → 松开 → 浏览器 http://192.168.1.1 → 上传 .ubi

## 刷后验收

    lsusb -t                     # 设备枚举，速率 480M/5000M
    ip -br link                  # 手机共享后应出现 usb0
    iw dev                       # WiFi phy 存在
    free -m                      # total ≈ 970MB
    df -h /overlay               # 剩余空间

## USB 共享配置

    uci set network.usbwan=interface
    uci set network.usbwan.proto='dhcp'
    uci set network.usbwan.device='usb0'
    uci set network.usbwan.metric='20'
    uci commit network
    uci add_list firewall.@zone[1].network='usbwan'
    uci commit firewall
    /etc/init.d/network reload

## 回滚

断电 → 按住 reset → 上电 → 192.168.1.1 → 刷回 Nwrt-QSDK12.2-2024-04-13 的 factory.bin
