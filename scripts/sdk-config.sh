#!/usr/bin/env bash
set -euo pipefail

# SDK 的 Config-build.in 继承固件选包。保留目标平台和 ABI，重新选择包。
sed -i -E '/^config (PACKAGE_|MODULE_DEFAULT_|DEFAULT_[a-z]|ALL_KMODS$)/,/^$/d' Config-build.in
grep -Fq 'apk mkpkg --sign $(BUILD_KEY_APK_SEC)' include/package-pack.mk
[[ "$REQUESTED_PACKAGES" != *$'\n'* ]] || exit 1
read -ra requested <<< "$REQUESTED_PACKAGES"
(( ${#requested[@]} > 0 )) || exit 1
printf 'CONFIG_ALL=n\nCONFIG_ALL_KMODS=n\nCONFIG_ALL_NONSHARED=n\nCONFIG_SIGNED_PACKAGES=y\n' > .config
for pkg in "${requested[@]}"; do
    [[ "$pkg" =~ ^[a-zA-Z0-9][a-zA-Z0-9.+_-]*$ ]] || { echo "Invalid package: $pkg"; exit 1; }
    printf 'CONFIG_PACKAGE_%s=m\n' "$pkg" >> .config
done

# SDK 默认忽略 linux 包，需显式扫描已随 SDK 保存的内核模块。
make IGNORE_PACKAGES= defconfig
for pkg in "${requested[@]}"; do
    grep -Fxq -e "CONFIG_PACKAGE_$pkg=m" -e "CONFIG_PACKAGE_$pkg=y" .config || {
        echo "::error::软件包不存在或不满足依赖 $pkg"
        exit 1
    }
done
