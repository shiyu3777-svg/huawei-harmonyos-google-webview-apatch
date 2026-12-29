#!/system/bin/sh
# SPDX-License-Identifier: MIT
set -eu
umask 077
die() { echo "$*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "Root required"
[ "$(getenforce)" = Enforcing ] || die "Expected SELinux Enforcing"
[ "$(getprop ro.build.version.sdk)" = 31 ] || die "Only API 31 supported"
cd "$(dirname "$0")"
base=/data/adb/modules
dest=$base/google_webview_system
[ -d "$base" ] || die "Missing modules directory"
[ ! -e "$dest" ] && [ ! -L "$dest" ] || die "Module exists"
[ ! -e /data/adb/modules_update/google_webview_system ] || die "Pending module"
grep -qx 'id=google_webview_system' template/module.prop || die "Wrong template"
state=$(dumpsys webviewupdate)
echo "$state" | grep -Fq 'Valid package com.huawei.webview ' || die "No valid Huawei fallback"
echo "$state" | grep -Fq 'Current WebView package (name, version): (com.huawei.webview,' || die "Select Huawei first"
pkg=com.google.android.webview
pm list packages -i "$pkg" | grep -Eq '^package:com\.google\.android\.webview +installer=com\.android\.vending$' || die "Install from Google Play first"
paths=$(pm path "$pkg")
[ "$(echo "$paths" | wc -l)" -eq 1 ] || die "Split or missing package"
case "$paths" in
  package:/data/app/*/base.apk) src=${paths#package:} ;;
  *) die "Unexpected APK location" ;;
esac
stage=$(mktemp -d /data/adb/webview.XXXXXX)
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM
dir=$stage/system/app/GoogleWebView
apk=$dir/GoogleWebView.apk
mkdir -p "$dir"
cp template/module.prop "$stage/module.prop"
cp "$src" "$apk"
cmp "$src" "$apk" || die "Copy mismatch"
[ "$(pm path "$pkg")" = "$paths" ] || die "Package changed during copy"
chown -R 0:0 "$stage"
chmod 755 "$stage" "$stage/system" "$stage/system/app" "$dir"
chmod 644 "$apk" "$stage/module.prop"
chcon -R u:object_r:system_file:s0 "$stage/system"
[ "$(getenforce)" = Enforcing ] || die "Unexpected SELinux state"
mkdir "$dest" || die "Destination occupied"
touch "$dest/disable"
chmod 755 "$dest"
mv "$stage/module.prop" "$stage/system" "$dest/"
rm "$dest/disable"
echo "Staged. Reboot and check provider validity before switching."
