#!/bin/bash
set -euo pipefail
app="${1:?App bundle path is required}"
root="$(cd "$(dirname "$0")/../.." && pwd)"
# Fork-only: mark the display name so this build is distinguishable from upstream.
# Bundle ID is unchanged, so settings and permissions carry over.
for key in CFBundleDisplayName CFBundleName; do
    /usr/libexec/PlistBuddy -c "Set :$key Remote Buddy AJ" "$app/Contents/Info.plist"
done
# Drop the upstream update feed so an in-app update cannot replace this build.
/usr/libexec/PlistBuddy -c "Delete :SUFeedURL" "$app/Contents/Info.plist"
cp "$root/scripts/fork/AppIcon.icns" "$app/Contents/Resources/AppIcon.icns"
cp "$root"/scripts/fork/MenuBarIcons/*.png "$app/Contents/Resources/MenuBarIcons/"
for lproj in "$app"/Contents/Resources/*.lproj; do
    sed -i '' -E '/^"(CFBundleDisplayName|CFBundleName|app\.name|menu\.about)" = /s/(Remote Buddy|遥控搭子|遙控搭子)/\1 AJ/' \
        "$lproj/InfoPlist.strings" "$lproj/Localizable.strings"
done
