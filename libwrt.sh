#!/bin/sh
set -e

# 新生成的无线接入点默认关闭，保留用户已有的无线配置。
wifi_config=package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc
sed -i "s/^set \${si}\\.disabled='0'$/set \${si}.disabled='1'/" "$wifi_config"
grep -Fxq "set \${si}.disabled='1'" "$wifi_config" || {
    echo "无法确认新建 WiFi 接入点已默认禁用，停止编译" >&2
    exit 1
}

rm -rf package/emortal/luci-app-athena-led
git clone --depth=1 https://github.com/NONGFAH/luci-app-athena-led package/luci-app-athena-led
chmod +x package/luci-app-athena-led/root/etc/init.d/athena_led package/luci-app-athena-led/root/usr/sbin/athena-led
