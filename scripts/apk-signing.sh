# Sourced by both build steps. The private key lives only for this step.
cd "$OPENWRT_PATH"
: "${APK_PRIVATE_KEY:?请设置 OPENWRT_APK_PRIVATE_KEY}"
key=$(mktemp "$RUNNER_TEMP/apk-key.XXXXXXXX")
trap 'rm -f "$key"' EXIT
printf '%s\n' "$APK_PRIVATE_KEY" > "$key"
unset APK_PRIVATE_KEY
openssl pkey -in "$key" -passin pass: -pubout -out public-key.pem
cmp -s public-key.pem "$GITHUB_WORKSPACE/keys/apk/public-key.pem" || {
  echo "::error::APK 私钥与仓库公钥不匹配"
  exit 1
}
ln -s "$key" private-key.pem
trap 'rm -f "$OPENWRT_PATH/private-key.pem" "$key"' EXIT
