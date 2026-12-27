<img width="768" src="https://github.com/openwrt/openwrt/blob/main/include/logo.png"/>

## 特别提示 [![](https://img.shields.io/badge/-个人免责声明-FFFFFF.svg)](#特别提示-)

- **本人不对任何人因使用本固件所遭受的任何理论或实际的损失承担责任！**

- **本固件禁止用于任何商业用途，请务必严格遵守国家互联网使用相关法律规定！**

## 项目说明 [![](https://img.shields.io/badge/-项目基本介绍-FFFFFF.svg)](#项目说明-)
- 固件默认管理地址：`192.168.1.1` 默认用户：`root` 默认密码：`password`
- 源码：[LibWrt](https://github.com/LiBwrt/LibWrt)
- 源码：[immortalwrt](https://github.com/immortalwrt/immortalwrt)
- 云编译来源：https://github.com/haiibo/OpenWrt

## 京东云 CS-02 和 SS-01 的 APK 软件源

`IPQ60XX-6.12-WIFI` 使用 GitHub Actions Secrets 中的 `OPENWRT_APK_PRIVATE_KEY` 签名，使用 `OBS_AK` 和 `OBS_SK` 上传到华为云 OBS 北京四的 `zs-openwrt-ci` 桶。

1. 定时构建或手动运行 `IPQ60XX-6.12-WIFI`，发布两台设备的固件、SDK、公钥、构建配置、源码版本和软件包源码快照。固件发布后，自动收集本次已生成的 `kmod-*.apk` 和已编译的依赖，生成 `Packages.tar.gz` 并上传签名软件源到 OBS。软件源发布失败时仍可下载固件。每次构建使用独立的 Release 标签 `IPQ60XX-6.12-WIFI-<run_id>-<run_attempt>`。
2. 如果只需重传 OBS，在 `IPQ60XX-Packages` 中填写完整的 Release 标签，留空 `packages` 并勾选 `upload_obs`。工作流会校验该版本的 `Packages.tar.gz` 和软件源地址，全量重传原有 APK 和签名索引，跳过 SDK、编译和重新签名，不修改 Release。
3. 需要安装软件时，在 Actions 中选择 `IPQ60XX-Packages` → Run workflow。填写完整的固件 Release 标签和空格分隔的包名，例如 `wireguard-tools kmod-wireguard luci-app-sqm`。仅支持含 `sdk.sha256` 和 `package-sources.tar.zst` 的新 Release。
4. 补编时保持 `upload_obs` 开启会合并该 Release 已有的 `Packages.tar.gz`、重新签名索引、更新离线包并发布 OBS。请保留这个离线包，后续补编要用它。关闭时只提供本次构建的 Actions Artifact，不修改 Release 和 OBS。

要给尚未发布内核模块的旧版本补包，可以在 `IPQ60XX-Packages` 的 `packages` 中单独填写 `@kmods`。工作流会用原始 `build.config` 和 SDK 打包 `kernel/linux` 提供的模块及可用依赖，不会重编固件。第三方驱动仍需按包名补编。

SDK 使用固件构建时的包定义、补丁和内核模块。它会编译所选包及依赖，部分包还需从上游下载源码。若内核缺少所需功能或模块，可能需要重编固件。

两台设备共用一个签名索引，路径为 `openwrt/ipq60xx/<run_id>-<run_attempt>/packages.adb`。先上传 APK，再上传索引。OBS 现有索引与上一份离线包一致时只上传本次产物，否则重新上传合并后的全部 APK。上传账号只需该前缀的 `PutObject` 权限。请通过[桶策略](https://support.huaweicloud.com/perms-cfg-obs/obs_40_0004.html)允许匿名读取该前缀下的对象（`GetObject`），无需开放列桶或匿名写入权限。仍在使用的固件需要保留对应目录。

固件会在 `/etc/apk/repositories.d/obs.list` 中添加本次构建的软件源，原有软件源仍保留。运行 `apk update` 即可刷新索引。对应 Release 也提供 `obs.list`，保留配置升级时可用它核对当前地址。

## 固件下载 [![](https://img.shields.io/badge/-编译状态及下载链接-FFFFFF.svg)](#固件下载-)
点击下表中 [![](https://img.shields.io/badge/下载-链接-blueviolet.svg?style=flat&logo=hack-the-box)](https://github.com/haiibo/OpenWrt/releases) 即可跳转到该设备固件下载页面
| 平台+设备名称 | 固件编译状态 | 配置文件 | 固件下载 |
| :-------------: | :-------------: | :-------------: | :-------------: |
| [![](https://img.shields.io/badge/IPQ60XX-ALL-32C955.svg?logo=openwrt)](https://github.com/breeze303/openwrt-ci/blob/main/.github/workflows/IPQ60XX-ALL.yml) | [![](https://github.com/breeze303/openwrt-ci/actions/workflows/IPQ60XX-ALL.yml/badge.svg)](https://github.com/breeze303/openwrt-ci/actions/workflows/IPQ60XX-ALL.yml) | [![](https://img.shields.io/badge/编译-配置-orange.svg?logo=apache-spark)](https://github.com/breeze303/openwrt-ci/blob/main/configs/ipq60xx-all.config) | [![](https://img.shields.io/badge/下载-链接-blueviolet.svg?logo=hack-the-box)](https://github.com/breeze303/openwrt-ci/releases/IPQ60XX-ALL) |
| [![](https://img.shields.io/badge/IPQ60XX-NOWIFI-32C955.svg?logo=openwrt)](https://github.com/breeze303/openwrt-ci/blob/main/.github/workflows/IPQ60XX-NOWIFI.yml) | [![](https://github.com/breeze303/openwrt-ci/actions/workflows/IPQ60XX-NOWIFI.yml/badge.svg)](https://github.com/breeze303/openwrt-ci/actions/workflows/IPQ60XX-WIFI.yml) | [![](https://img.shields.io/badge/编译-配置-orange.svg?logo=apache-spark)](https://github.com/breeze303/openwrt-ci/blob/main/configs/ipq60xx.config) | [![](https://img.shields.io/badge/下载-链接-blueviolet.svg?logo=hack-the-box)](https://github.com/breeze303/openwrt-ci/releases/IPQ60XX-NOWIFI) |
| [![](https://img.shields.io/badge/IPQ807X-WIFI-32C955.svg?logo=openwrt)](https://github.com/breeze303/OpenWrt/blob/main/.github/workflows/IPQ807X-WIFI.yml) | [![](https://github.com/breeze303/OpenWrt/actions/workflows/IPQ807X-WIFI.yml/badge.svg)](https://github.com/breeze303/OpenWrt/actions/workflows/IPQ807X-WIFI.yml) | [![](https://img.shields.io/badge/编译-配置-orange.svg?logo=apache-spark)](https://github.com/breeze303/OpenWrt/blob/main/configs/ipq807x-wifi.config) | [![](https://img.shields.io/badge/下载-链接-blueviolet.svg?logo=hack-the-box)](https://github.com/breeze303/OpenWrt/releases/IPQ807X-WIFI) |
| [![](https://img.shields.io/badge/X86-64-32C955.svg?logo=openwrt)](https://github.com/breeze303/openwrt-ci/blob/main/.github/workflows/X86-64.yml) | [![](https://github.com/breeze303/openwrt-ci/actions/workflows/X86-64.yml/badge.svg)](https://github.com/breeze303/openwrt-ci/actions/workflows/X86-64.yml) | [![](https://img.shields.io/badge/编译-配置-orange.svg?logo=apache-spark)](https://github.com/breeze303/openwrt-ci/blob/main/configs/x86-64.config) | [![](https://img.shields.io/badge/下载-链接-blueviolet.svg?logo=hack-the-box)](https://github.com/breeze303/openwrt-ci/releases/tag/X86-64) |


## 定制固件 [![](https://img.shields.io/badge/-项目基本编译教程-FFFFFF.svg)](#定制固件-)
1. 首先要登录 Gihub 账号，然后 Fork 此项目到你自己的 Github 仓库
2. 修改 `configs` 目录对应文件添加或删除插件，或者上传自己的 `xx.config` 配置文件
3. 插件对应名称及功能请参考恩山网友帖子：[Applications 添加插件应用说明](https://www.right.com.cn/forum/thread-3682029-1-1.html)
4. 如需修改默认 IP、添加或删除插件包以及一些其他设置请在 `diy-script.sh` 文件内修改
5. 添加或修改 `xx.yml` 文件，最后点击 `Actions` 运行要编译的 `workflow` 即可开始编译
6. 编译大概需要3-5小时，编译完成后在仓库主页 [Releases](https://github.com/haiibo/OpenWrt/releases) 对应 Tag 标签内下载固件

如果你觉得修改 config 文件麻烦，那么你可以点击此处尝试本地提取 https://github.com/LiBwrt/LibWrt

**如果看不懂编译界面可以参考 YouTube 视频：[软路由固件 OpenWrt 编译界面设置](https://www.youtube.com/watch?v=jEE_J6-4E3Y&list=WL&index=7)**


<a href="#readme">
<img src="https://img.shields.io/badge/-返回顶部-FFFFFF.svg" title="返回顶部" align="right"/>
</a>
