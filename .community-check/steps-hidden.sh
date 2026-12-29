swiftc -O -o other "$here/other.swift" && swiftc -O -swift-version 5 -o hide "$here/hide.swift" || exit 1
./other Source 900 420 & src=$!; sleep 3
probe() { set -- "$1" "${2:-}"; mode=$1; b="$PWD/Probe-$mode.app"; mkdir -p "$b/Contents/MacOS"; cp hide "$b/Contents/MacOS/Probe"
  plutil -create xml1 "$b/Contents/Info.plist"; for kv in "CFBundleIdentifier check.probe.$mode" "CFBundleExecutable Probe" "CFBundlePackageType APPL" "CFBundleName Probe"; do plutil -insert ${kv% *} -string "${kv#* }" "$b/Contents/Info.plist"; done
  plutil -insert CFBundleURLTypes -json '[{"CFBundleURLName":"probe","CFBundleURLSchemes":["probehide"]}]' "$b/Contents/Info.plist"; codesign -s - -f "$b" 2>/dev/null
  echo "=== probe $mode $2"; open -n --stdout "$PWD/$mode$2.log" --stderr "$PWD/$mode$2.log" "$b" --args "$mode"; sleep 4; p=$(pgrep -f "$b/Contents/MacOS/" | head -1)
  osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $p) to false"; sleep 2
  osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $src) to true"; sleep 1.5
  if [ "$2" = show ]; then osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $p) to true"; sleep 2; fi
  open -a "$b" "probehide:x"; sleep 4; cat "$mode$2.log"; ./pointer windows | awk -v p=$p -v s=$src '$2==p||$2==s' | cut -c1-200; kill $p; sleep 1; }
probe none; probe window; probe keep; probe none show; probe window show
echo "=== Crest"; launch hidden; page red; key 'keystroke "n" using command down'; sleep 5; page green
raise() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to perform action \"AXRaise\" of (first window whose name starts with \"$1\")" >/dev/null 2>&1; sleep 1; }
names() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get name of every window"; }
vis() { osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $pid) to $1"; }
front() { osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $1) to true"; sleep 1.5; }
for i in 1 2 3; do
  front $pid; raise green; raise red; echo "$i before: $(names)"; vis false; sleep 2; front $src
  if [ $i = 3 ]; then vis true; sleep 2; echo "$i shown again, no link: $(names)"; continue; fi
  open -a "$app" "http://127.0.0.1:8810/blue"; for t in 1 2 3 4 5 6; do sleep 0.7; echo "  $i after link: $(names)"; done
  key 'keystroke "w" using command down'; sleep 2; echo "$i Quick Window closed: $(names)"
done
kill $pid $src; exit 0
