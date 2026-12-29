set -uo pipefail
here="$PWD/.menu-check"; cd "$RUNNER_TEMP"; sw_vers -productVersion
if [ "$VERSION" = release ]; then
  curl -fsSL -o c.dmg "https://github.com/crest-browser/Crest/releases/download/$TAG/$DMG" && hdiutil attach -nobrowse -quiet c.dmg -mountpoint "$PWD/vol" && ditto "$PWD/vol/Crest.app" "$PWD/smoke/Crest.app"
  app="$PWD/smoke/Crest.app"; bin=Chromium
else ditto -x -k CrestSmoke.zip smoke; app="$PWD/smoke/CrestNativeCore.app"; bin=CrestNativeCore; fi
xattr -cr "$app"; ls "$app/Contents/MacOS"
swiftc -o ax "$here/ax.swift"; swiftc -o pointer "$here/pointer.swift"
: > web.log; python3 "$here/server.py" web.log & sleep 1
launch() { defaults write "com.pauldavis.crest.isolated.close-$1" crest.onboarding.completed -bool YES
  open -n --env CREST_ISOLATED_SESSION=1 --env CREST_ISOLATED_PERSISTENCE_ID="close-$1" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args -ApplePersistenceIgnoreState YES; sleep 14
  pid=$(pgrep -f "$app/Contents/MacOS/$bin" | head -1); echo "=== $VERSION launch $1 (pid $pid)"; }
osa() { osascript -e 'tell application "System Events" to tell (first process whose unix id is '"$pid"')' "$@" -e 'end tell' 2>&1; }
key() { osa -e 'set frontmost to true' -e "$1" | grep -v '^$'; }
pick() { osa -e 'set frontmost to true' -e "click menu item \"$2\" of menu 1 of menu bar item \"$1\" of menu bar 1" | grep -i error; }
windows() { osa -e 'count windows'; }
shot() { screencapture -x "$1.png"; sips -Z 1300 -s format jpeg -s formatOptions 60 "$1.png" --out "$1.jpg" >/dev/null; echo "SHOT $VERSION-mac-$1 $(base64 -i "$1.jpg" | tr -d '\n')"; }
visit() { key "keystroke \"127.0.0.1:8123/busy/$1\""; key 'key code 36'; sleep 2.5; }
stir() { key 'keystroke "=" using command down'; key 'keystroke "s" using command down'; }
close_key() { key 'keystroke "w" using {command down, shift down}'; }
close_menu() { pick File "Close Window"; }
check() { if kill -0 "$pid" 2>/dev/null; then echo "ALIVE after $1, windows $(windows), pages asked $(grep -c busy web.log)"; else echo "GONE after $1"; fi; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i crest; }
objects() { echo "OBJECTS $1"; sudo heap "$pid" 2>/dev/null | grep -vE "SwiftUI|KeyPath" | grep -E "BrowserMacWindows|ShellHost|RuntimeShell|BrowserMacShell|CommandReadingsModel |CommandReadingsCache|BrowserRootModel |BrowserMacWindowModel |BrowserQuickWindowModel |BrowserStore |BrowserMacWindow |BrowserPagePool " | awk '{print "  ",$1,$4,$5}'; }
launch a; visit first; shot start; check start; objects start
for n in 1 2 3 4 5 6 7 8 9 10; do key 'keystroke "n" using command down'; sleep 1.5; key 'keystroke "t" using command down'; sleep 0.7; visit "w$n"; [ $n = 1 ] && shot window; stir; [ $((n % 2)) = 0 ] && close_key || close_menu; sleep 1; done; check windows; sleep 8; objects windows
for n in 1 2 3 4 5 6; do key 'keystroke "n" using {command down, shift down}'; sleep 1.5; key 'keystroke "t" using command down'; sleep 0.7; visit "p$n"; [ $n = 1 ] && shot private; stir; [ $((n % 2)) = 0 ] && close_key || close_menu; sleep 1; done; check private; sleep 8; objects private
for n in 1 2 3 4 5 6; do key 'keystroke "n" using {command down, option down, shift down}'; sleep 1.5; visit "q$n"; [ $n = 1 ] && shot quick; key 'keystroke "=" using command down'; [ $((n % 2)) = 0 ] && key 'keystroke "w" using command down' || close_menu; sleep 1; done; check quick; sleep 8; objects quick
for n in 1 2 3 4 5; do stir; close_menu; sleep 1.5; echo "  last closed, windows $(windows)"; key 'keystroke "n" using command down'; sleep 2; key 'keystroke "t" using command down'; sleep 0.7; visit "l$n"; done; check last; sleep 8; objects last; shot last
quits() { for n in 1 2 3; do key 'keystroke "n" using command down'; sleep 1.5; key 'keystroke "t" using command down'; sleep 0.7; visit "x$n"; done; key 'keystroke "n" using {command down, shift down}'; sleep 1.5; key 'keystroke "n" using {command down, option down, shift down}'; sleep 1.5; stir; echo "  quitting with windows $(windows)"
  key 'keystroke "q" using command down'; for _ in $(seq 100); do kill -0 "$pid" 2>/dev/null || { echo "QUIT"; break; }; sleep 0.2; done; kill -0 "$pid" 2>/dev/null && { echo "STILL OPEN"; shot "quit$1"; kill "$pid"; sleep 3; }; }
quits 1; for n in 2 3; do launch "b$n"; visit first; quits $n; done
sleep 20; echo "CRASH REPORTS: $(ls ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | grep -ci 'crest.*ips')"; for f in ~/Library/Logs/DiagnosticReports/Crest*.ips; do [ -f "$f" ] && { echo "$f"; grep -oE '"symbol":"[^"]*"' "$f" | head -25; }; done
echo "PART DONE"; exit 0
