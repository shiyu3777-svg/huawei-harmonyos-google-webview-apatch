# 华为平板 X（推特）登录反复出现 Cloudflare 验证

[项目首页](../README.md) · [English](troubleshooting.en.md)

## 先判断卡在哪一步

用同一台平板和同一网络，在浏览器打开 [x.com](https://x.com/)，与 X 应用内的登录页面对比。

- **浏览器和应用都反复验证**：先检查系统日期和时间，换一个可信网络再试。若两个入口仍失败，先暂停安装模块，无法仅凭这个现象确定是 WebView 问题。
- **浏览器能登录，应用通过验证后又回到原页**：与本项目处理的症状接近。先更新 X 并重新打开，再检查下方的 WebView 状态。
- **只看到转圈、白屏或账号限制提示**：转圈本身不能证明出现了 Cloudflare 循环。若提示账号受限，请按 X 的账号恢复流程处理。

## 检查当前内核

以下命令只读取状态。请在已授权 ADB 的电脑上运行。

```sh
adb shell dumpsys webviewupdate
adb shell getenforce
```

| 看到的结果 | 下一步 |
|---|---|
| Current 是华为，已从 Play 安装 Google WebView，但 Google 未列为有效提供方 | 核对机型、固件和救援条件。仅 DBY-W09、鸿蒙 4.2.0.213、API 31 的手工方案有实测记录。符合条件再读[安装步骤](../README.md#安装与验证)。 |
| 安装脚本提示 Module exists 或 Pending module | 停止重复安装。先到 APatch 检查现有模块及待生效的更改，不要覆盖目录。 |
| 出现 Split or missing package 或 Unexpected APK location | 脚本只处理单个原版 base.apk。不要合并分包、重签或下载来路不明的 APK。 |
| 挂载重启后 Google 仍无效 | 检查 APatch 中模块与 Magic Mount-rs 是否启用。核对报错对应的包名，Chrome 的签名错误不能说明 Google WebView 也无效。若 Google 本身无效，保留华为，不要强制切换。 |
| Current 和 Preferred 都是 Google，但仍在循环 | 重新打开 X，再对比浏览器。若重启后仍无改善，无需反复安装。可按下方步骤回滚。 |

实测重启后 Google WebView 为 159.0.8154.107，RELRO 启动和完成均为 2，SELinux 为 Enforcing。2/2 是该设备的记录，不能单独证明登录一定成功。若 SELinux 不是 Enforcing，请停止操作。更新后的兼容性未经验证。

## 回滚和求助

能正常开机时，按[首页](../README.md)的 E 切回华为，确认 Current 显示 com.huawei.webview 后再执行 F 禁用模块并重启。无法开机时，使用 APatch 的模块禁用功能，或在能解密数据的恢复环境中按 G 救援。

反馈时只提供机型、系统版本、WebView 版本、当前提供方和失败步骤。请勿上传完整日志、截图中的账号、设备序列号、个人路径、APK 或密钥。
