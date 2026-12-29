# Huawei HarmonyOS X (Twitter) Login Cloudflare Verification Loop Fix
**APatch + Magic Mount-rs | 华为鸿蒙 Google WebView 系统级挂载**

[English](#english) · [v1.0.0 ZIP & SHA-256](https://github.com/shiyu3777-svg/huawei-harmonyos-google-webview-apatch/releases/tag/v1.0.0) · [MIT](LICENSE)

[中文故障排查](docs/troubleshooting.zh-CN.md) · [English troubleshooting guide](docs/troubleshooting.en.md)

## 中文

**华为平板上出现「推特无限人机验证」或「鸿蒙 X 登录一直转圈」？** 如果通过 Cloudflare 验证后又回到同一页面，先按[故障排查指南](docs/troubleshooting.zh-CN.md)对比浏览器和 X 应用的登录情况，再判断是否需要切换 WebView。

在一台 MatePad 11 上，X（Twitter）登录页面反复出现 Cloudflare 验证。将 Google Android System WebView 挂载为系统应用并通过系统原生命令切换后，用户成功登录。此方法不跳过网站验证，不修改签名校验，不关闭 SELinux，也不删除华为 WebView。

| 用户实测 / User-reported test | 结果 / Result |
|---|---|
| Huawei MatePad 11 (2021) | DBY-W09 · HarmonyOS 4.2.0.213 · Android API 31 |
| Google Android System WebView | 159.0.8154.107 · current & preferred after reboot |
| Huawei WebView | 14.0.2.307 · valid fallback |
| SELinux / RELRO | Enforcing · 2 started / 2 finished |

**范围与风险**　实测的是手工配置和重启持久性。新脚本未在真机运行。只针对上述环境，其他机型、固件、HarmonyOS NEXT、分包安装、Play 自动更新、重装与 OTA 后的行为均未验证。登录循环也可能有其他原因。Root 操作可能导致无法启动或应用白屏。请先备份并确认有能访问 /data/adb 的救援方式。

### 安装与验证

1. 需要已正常工作的 APatch、Magic Mount-rs、已授权的 ADB 和可用的华为 WebView。先在系统中选用华为内核。自行从[官方 Google Play](https://play.google.com/store/apps/details?id=com.google.android.webview) 安装稳定版。只用有权使用的原版。脚本在设备本地提取单个 base.apk，逐字节比较，不解包、重签或上传。安装来源记录不能单独证明签名真伪。
2. 下载 Release 附件，按下方 A 核对 SHA-256 后解压。ZIP 是脚本和模板，不能直接刷入。检查脚本，在解压目录执行 B。仅在显示 Staged 后重启。检查失败就停止，勿强制覆盖现有模块。
3. 重启完成执行 C。确认 Google 和华为均显示 Valid package 且为所有用户启用，再执行 D。核对当前及首选提供方、RELRO 完成数和 Enforcing，重开 X 测试。再次重启后重复 C 检查持久性。若签名不符或提供方无效，停止并回滚。

### 卸载与救援

执行 E，确认当前已是华为后才执行 F。重启并用 C 复查，再从 APatch 移除已禁用模块并重启。Play 安装的应用另行管理。若无法启动，在可解密数据的恢复环境以 root 执行 G，或用 APatch 的模块禁用功能救援。恢复启动后选回华为。更新前建议先回滚，确认新版本兼容后再重新安装。不要长期使用过期内核。

## English

**Stuck on “Verify you are human” or a spinning X login screen on a Huawei MatePad?** Compare browser and app sign-in using the [troubleshooting guide](docs/troubleshooting.en.md) before changing the WebView provider.

On the tablet above, X (Twitter) sign-in repeatedly returned to a Cloudflare challenge. Mounting Google WebView as a system app and selecting it through Android's WebView service restored sign-in. The manual setup survived reboot. This does not bypass challenges, patch signature checks, disable SELinux or remove Huawei WebView.

**Scope and risk.** The new installer has not been tested on hardware. Only the manual configuration in the table was reported working. Other devices, firmware, HarmonyOS NEXT, split APKs, Play updates, reinstalls and OTA behavior are unverified. Other login loops may have different causes. Root changes can prevent boot or break embedded pages. Back up first and ensure recovery access to /data/adb.

### Install and verify

1. Start with working APatch, Magic Mount-rs, authorized ADB and Huawei WebView selected. Install stable Android System WebView yourself from [Google Play](https://play.google.com/store/apps/details?id=com.google.android.webview). Use only an authorized original. The script extracts one local base.apk and compares the copy byte for byte without repacking, re-signing or uploading. Installer metadata alone cannot authenticate a signer.
2. Verify the release asset with A against SHA256SUMS. Extract and review it. This is a script kit, not a flashable ZIP. Run B from the extracted directory. Reboot only after “Staged”. Stop on failure and never overwrite an existing module.
3. After boot, run C. Proceed to D only if both providers are valid and enabled for all users. Check current and preferred providers, completed RELRO count and Enforcing. Reopen X. Reboot again and repeat C. Roll back if invalid or rejected by signature checks.

### Uninstall and rescue

Run E and confirm Huawei is current before F. After reboot verify with C, remove the disabled module in APatch and reboot. Manage the Play app separately. If boot fails, run G as root in recovery with decrypted data or disable modules using APatch recovery features. Select Huawei after boot. Roll back before changes and reinstall only after verifying compatibility. Avoid stale WebView builds.

## 共用命令 / Shared commands

**A · 校验 / Verify (PowerShell)**
```powershell
Get-FileHash ./webview-kit-v1.0.0.zip -Algorithm SHA256
```

**B · 安装 / Install** — use a fresh staging directory / 使用空的临时目录
```sh
adb shell mkdir /data/local/tmp/gwv-kit
adb push install.sh template /data/local/tmp/gwv-kit/
adb shell "su -c 'sh /data/local/tmp/gwv-kit/install.sh'"
```
**仅成功后 / Only after success**
```sh
adb reboot
```

**C · 状态 / Status**
```sh
adb shell dumpsys webviewupdate
adb shell getenforce
```

**D · 选择 Google / Select Google**
```sh
adb shell cmd webviewupdate set-webview-implementation com.google.android.webview
adb shell dumpsys webviewupdate
adb shell getenforce
```

**E · 切回华为 / Restore Huawei**
```sh
adb shell cmd webviewupdate set-webview-implementation com.huawei.webview
adb shell dumpsys webviewupdate
```

**F · 禁用 / Disable**
```sh
adb shell "su -c 'touch /data/adb/modules/google_webview_system/disable'"
adb reboot
```

**G · 仅紧急救援 / Emergency recovery shell only**
```sh
touch /data/adb/modules/google_webview_system/disable
```

### 模块布局 / Module layout

```text
/data/adb/modules/google_webview_system/
├── module.prop
└── system/app/GoogleWebView/GoogleWebView.apk
```

目录 / directories 0755 · module.prop & APK 0644 · root:root · system subtree / 子树 `u:object_r:system_file:s0`.

### 隐私、许可与致谢 / Privacy, license and credits

脚本不联网、不采集遥测。反馈只需机型、版本和脱敏状态，请勿上传 APK、密钥、账号、序列号、个人路径或完整日志。MIT 仅适用于原创脚本和模块模板。第三方软件、商标及文档不在授权范围内。遵守当地法律及适用服务条款，仅操作获授权设备。本项目独立维护。感谢 GPT 协助排查和整理，感谢用户实测。

No network calls or telemetry in the installer. Report only model, versions and redacted status. Never post APKs, keys, accounts, serial numbers, personal paths or raw logs. MIT covers only the original script and module template. Documentation, third-party software and trademarks are excluded. Follow applicable laws and terms. Use authorized devices only. Independent project. Thanks to GPT for troubleshooting and documentation help, and to the user for device testing.
