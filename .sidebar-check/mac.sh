set -uo pipefail
here="$PWD/.sidebar-check"; cd "$RUNNER_TEMP"; sw_vers | tail -2; ditto -x -k CrestSmoke.zip smoke; app="$PWD/smoke/CrestNativeCore.app"; xattr -cr "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
swiftc -O -o pointer "$here/pointer.swift"; swiftc -O -o ax "$here/ax.swift" 2>/dev/null
id=width; defaults write "com.pauldavis.crest.isolated.$id" crest.onboarding.completed -bool YES
X=40; Y=40; W=1360; H=860
se() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid)" -e "$1" -e 'end tell' 2>&1 | tail -1; }
launch() { open -n --env CREST_ISOLATED_SESSION=1 --env "CREST_ISOLATED_PERSISTENCE_ID=$id" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args -ApplePersistenceIgnoreState YES
  sleep 16; pid=$(pgrep -f "$app/Contents/MacOS/CrestNativeCore" | head -1); echo "launched as $pid"; se 'set frontmost to true'; se "set position of window 1 to {$X, $Y}"; se "set size of window 1 to {$W, $H}"; sleep 2; }
quit() { se 'set frontmost to true'; osascript -e 'tell application "System Events" to keystroke "q" using command down'; for _ in $(seq 100); do kill -0 $pid 2>/dev/null || { echo quit; return; }; sleep 0.2; done; echo "STILL RUNNING"; }
shot() { screencapture -x -R$X,$Y,$W,$H "$1.png"; sips -Z 1360 -s format jpeg -s formatOptions 60 "$1.png" --out "$1.jpg" >/dev/null; echo "SHOT $VERSION-$1 $(base64 -i "$1.jpg" | tr -d '\n')"; }
width() { echo "WIDTH $1: $(./ax "$pid" "Resize Sidebar" | head -1)"; echo "   kept: $(defaults read "com.pauldavis.crest.isolated.$id" crest.sidebar.width.mac 2>&1 | tail -1)"; }
edge() { ./ax "$pid" "Resize Sidebar" | head -1 | sed 's/.*frame: //' | awk '{print $1+$3/2+2, $2+$4/2}'; }
narrow() { read -r x y <<<"$(edge)"; echo "drag from $x $y"; ./pointer hold $x $y $((X+60)) $y; sleep 0.5; ./pointer release $((X+60)) $y; sleep 1; }
layout() { se "click menu item \"$1\" of menu 1 of menu item \"Layout\" of menu \"View\" of menu bar 1"; sleep 2; }
launch; width "first launch, the default layout"; narrow; width "default layout, dragged to its narrowest"; shot 1-default-narrow
quit; launch; width "default layout, reopened"
layout "Top Bar"; width "Top Bar"; narrow; width "Top Bar, dragged to its narrowest"; shot 2-topbar-narrow
quit; launch; width "Top Bar, reopened"; shot 3-topbar-reopened
quit; launch; width "Top Bar, reopened again"
layout "Customize Layout…"; shot 4-editor; ./ax "$pid" "Sidebar" | head -12
kill $pid; exit 0
