#!/bin/bash
# Local macOS build. No uploads, credentials or signing identities are used.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "$(uname -s)" != Darwin ]]; then
  echo 'Cần chạy trên máy Mac đã cài Xcode và Flutter.' >&2
  exit 1
fi
command -v flutter >/dev/null || { echo 'Không tìm thấy Flutter trong PATH.' >&2; exit 1; }
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
flutter pub get
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter build ios --release --no-codesign --no-pub

app="$PWD/build/ios/iphoneos/Runner.app"
test -s "$app/Runner"
test -s "$app/Frameworks/App.framework/App"
test -s "$app/Frameworks/Flutter.framework/Flutter"
for binary in "$app/Runner" "$app/Frameworks/App.framework/App" "$app/Frameworks/Flutter.framework/Flutter"; do
  xcrun lipo "$binary" -verify_arch arm64
done
plist="$app/Info.plist"
/usr/bin/plutil -lint "$plist"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleSupportedPlatforms:0' "$plist")" = iPhoneOS
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")"
name="MON_Demo_v$version.ipa"
out="$PWD/build/demo"
mkdir -p "$out"
work="$(mktemp -d "$out/pack.XXXXXXXX")"
mkdir "$work/Payload"
ditto "$app" "$work/Payload/Runner.app"
(
  cd "$work"
  ditto -c -k --norsrc --keepParent Payload "$name"
  unzip -tq "$name"
  unzip -Z1 "$name" | grep -Fx 'Payload/Runner.app/Runner'
  unzip -Z1 "$name" | grep -Fx 'Payload/Runner.app/Frameworks/App.framework/App'
  shasum -a 256 "$name" > "$name.sha256"
)
mv "$work/$name" "$out/$name"
mv "$work/$name.sha256" "$out/$name.sha256"
echo "IPA chưa ký, cần ký trước khi cài lên iPhone."
echo "$out/$name"
