#!/bin/sh
set -e

# 仅对已验证的 OpenAppFilter 版本应用内核编译兼容补丁。
oaf=feeds/packages/net/open-app-filter
if grep -q '^PKG_SOURCE_VERSION:=569f93bfd56afc3ae8c21f13fc973926ff6629a5$' "$oaf/Makefile"; then
    install -Dm644 "$GITHUB_WORKSPACE/scripts/010-oaf-linux-6.12.patch" "$oaf/patches/010-oaf-linux-6.12.patch"
fi

# backports 6.18 的 napi_dev 已是指针，NSS 补丁的 SDIO 和 AHB 调用仍多取了一次地址。
ath10k_patch=package/kernel/mac80211/patches/nss/ath10k/999-800-ath10k-Add-threaded-napi.patch
if [ -f "$ath10k_patch" ]; then
    sed -i 's/dev_set_threaded(&ar->napi_dev, true)/dev_set_threaded(ar->napi_dev, true)/g' "$ath10k_patch"
fi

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
