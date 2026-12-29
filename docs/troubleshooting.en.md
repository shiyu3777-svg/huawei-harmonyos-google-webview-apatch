# Huawei MatePad X (Twitter) login stuck in a Cloudflare verification loop

[Project home](../README.md) · [中文](troubleshooting.zh-CN.md)

## Identify where sign-in fails

Open [x.com](https://x.com/) in a browser on the same tablet and network. Compare it with the sign-in screen inside X.

- **Both keep asking for verification.** Check the device date and time, then try another trusted network. If both still fail, hold off on installing the module. This symptom alone does not isolate WebView as the cause.
- **The browser works but the app returns to the challenge after verification.** This resembles the reported case. Update and reopen X, then check the provider below.
- **Only a spinner, blank screen or account restriction appears.** A spinner alone does not establish a Cloudflare loop. For account restrictions, follow X’s account recovery process.

## Check the active provider

Run these read-only commands from a computer authorized for ADB.

```sh
adb shell dumpsys webviewupdate
adb shell getenforce
```

| Observation | Next step |
|---|---|
| Huawei is current. Google WebView is installed from Play but is absent from the valid providers. | Check the firmware and recovery prerequisites. Only the manual setup on DBY-W09 with HarmonyOS 4.2.0.213 and API 31 was tested. If your setup matches, read [Install and verify](../README.md#install-and-verify). |
| Module exists or Pending module | Stop. Check APatch for an existing module or pending changes before trying again. Do not overwrite the directory. |
| Split or missing package or Unexpected APK location | The installer accepts a single original base.apk. Do not merge splits, re-sign packages or download unofficial APKs. |
| Google remains invalid after mounting and rebooting. | Check that the module and Magic Mount-rs are enabled in APatch. Read the package name next to any signature error. An error for Chrome does not establish that Google WebView is invalid. If Google WebView itself is invalid, keep Huawei selected. |
| Both Current and Preferred show Google, but the loop persists. | Reopen X and repeat the browser comparison. If rebooting does not help, avoid repeated installs and consider rollback. |

After reboot, the tested device reported Google WebView 159.0.8154.107, two RELRO processes started and two finished, and SELinux Enforcing. A 2/2 count alone does not establish successful sign-in. Stop if SELinux is not Enforcing. Compatibility after updates remains unverified.

## Roll back or report a problem

If Android boots, use step E in the [README](../README.md) to restore Huawei. Confirm Current shows com.huawei.webview before using F to disable the module and reboot. If Android cannot boot, disable modules through APatch or use G in recovery with decrypted data.

Share only the model, firmware, WebView version, active provider and failing step. Omit raw logs, account details in screenshots, serial numbers, personal paths, APKs and keys.
