swiftc -O -o other "$here/other.swift" && swiftc -O -swift-version 5 -o hide "$here/hide.swift" || exit 1
./other Source 900 420 & src=$!; sleep 3
probe() { set -- "$1" "${2:-}"; mode=$1; b="$PWD/Probe-$mode.app"; mkdir -p "$b/Contents/MacOS"; cp hide "$b/Contents/MacOS/Probe"
  plutil -create xml1 "$b/Contents/Info.plist"; for kv in "CFBundleIdentifier check.probe.$mode" "CFBundleExecutable Probe" "CFBundlePackageType APPL" "CFBundleName Probe"; do plutil -insert ${kv% *} -string "${kv#* }" "$b/Contents/Info.plist"; done
  plutil -insert CFBundleURLTypes -json '[{"CFBundleURLName":"probe","CFBundleURLSchemes":["probehide"]}]' "$b/Contents/Info.plist"; codesign -s - -f "$b" 2>/dev/null
  echo "=== probe $mode $2"; open -n --stdout "$PWD/$mode$2.log" --stderr "$PWD/$mode$2.log" "$b" --args "$mode" "$src"; sleep 4; p=$(pgrep -f "$b/Contents/MacOS/" | head -1)
  osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $p) to false"; sleep 2
  osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $src) to true"; sleep 1.5
  if [ "$2" = show ]; then osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $p) to true"; sleep 2; fi
  open -a "$b" "probehide:x"; sleep 4; cat "$mode$2.log"; ./pointer windows | awk -v p=$p -v s=$src '$2==p||$2==s' | cut -c1-200; kill $p; sleep 1; }
for i in a b c d; do probe next $i; done; for i in a b c; do probe crest $i; done; probe next show
kill $src; exit 0
