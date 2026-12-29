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
pick() { ./ax "$pid" "Left Sidebar," | head -1 | cut -d'|' -f1; }
grab() { ./ax "$pid" "Left Sidebar" | grep "16.0 64.0" | sed 's/.*frame: //' | awk '{print $1+$3/2, $2+$4/2}'; }
pull() { read -r x y <<<"$(grab)"; ./pointer hold $x $y $1 $y; sleep 1; ./pointer release $1 $y; sleep 2; echo "EDITOR pulled to $1: $(grab) $(pick)"; }
launch; layout "Top Bar"; width "Top Bar"; layout "Customize Layout…"; pull 400; pull 90; shot 5-editor-narrowest
se 'click button "Done" of window 1'; osascript -e 'tell application "System Events" to key code 53'; sleep 2; width "after the editor"
quit; launch; width "reopened after the editor"; shot 6-reopened
kill $pid; exit 0
