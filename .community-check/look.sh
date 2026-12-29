set -uo pipefail
here="$PWD/.community-check"; cd "$RUNNER_TEMP"; mkdir -p smoke out; ditto -x -k CrestChromium.zip smoke; app="$PWD/smoke/Crest Check.app"; xattr -cr "$app"; sw_vers | tail -2
for t in ax pointer rec keys; do swiftc -O -o $t "$here/$t.swift" || exit 1; done
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
python3 "$here/server.py" & sleep 1; curl -s localhost:8810/red | head -c 60; echo; ./pointer windows | tail -2
X=60; Y=60; WW=1200; HH=760
se() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid)" -e "$1" -e 'end tell' 2>&1 | tail -1; }
key() { se 'set frontmost to true' >/dev/null; osascript -e "tell application \"System Events\" to $1"; }
launch() { name=$1; [ -n "${pid:-}" ] && { kill "$pid"; sleep 4; }; defaults write "com.pauldavis.crest.isolated.pr-$name" crest.onboarding.completed -bool YES
  open -n --env CREST_ISOLATED_SESSION=1 --env CREST_ISOLATED_PERSISTENCE_ID="pr-$name" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args --crest-control-plane "--user-data-dir=$PWD/profile-$name" --no-first-run --no-default-browser-check --use-mock-keychain -ApplePersistenceIgnoreState YES; sleep 20
  pid=$(pgrep -f "$app/Contents/MacOS/" | head -1); se 'set frontmost to true'; se "set position of window 1 to {$X, $Y}"; se "set size of window 1 to {$WW, $HH}"; sleep 2
  win=$(./pointer windows | awk -v p=$pid '$2==p' | grep ' 0 {' | head -1 | awk '{print $1}'); echo "=== $VERSION $name pid $pid window $win"; }
page() { key 'keystroke "t" using command down'; sleep 2; key "keystroke \"127.0.0.1:8810/$1\""; sleep 0.5; key 'key code 36'; sleep 6; ./ax "$pid" state >/dev/null; sleep 1; }
shot() { screencapture -x -R$X,$Y,$WW,$HH "out/$1.png"; }
click() { at=$(./ax "$pid" find "$1" | sed -n "${2:-1}p"); [ -z "$at" ] && { echo "MISSING $1"; return 1; }; ./pointer click $at; }
record() { ./rec "$win" "$PWD/out/$1.mov" "$2" & recorder=$!; sleep 1.5; }
launch peek; page red; shot peek-0-start
for i in 1 2 3; do
  at=$(./ax "$pid" find "peek link" | head -1); echo "link $at"; ./pointer peek $at; sleep 4; ./ax "$pid" dump | grep -i "peek-" | head -6; [ $i = 1 ] && shot peek-1-open
  record "peek-$i" 4; click "peek-open-selected-space"; wait $recorder; [ $i = 1 ] && shot peek-2-kept
  page red
done
launch tabs; page red; page green; page blue; page white
for ms in 60 120 180 230 300 600; do record "tab-$ms" 3; ./keys ctrltab $ms; wait $recorder; sleep 1; done
shot tabs-end
launch side; page white; shot side-0-docked
se 'click (first menu item of menu 1 of menu bar item "View" of menu bar 1 whose name contains "Hide Sidebar")'; sleep 2; ./pointer move 700 420; sleep 1; shot side-1-hidden
for i in 1 2 3; do
  ./pointer move $((X+3)) 420; sleep 0.3; ./pointer move $((X+1)) 424; sleep 2; [ $i = 1 ] && shot side-2-floating
  record "side-$i" 4; ./pointer move 800 430; wait $recorder; sleep 1
done
se 'click (first menu item of menu 1 of menu bar item "View" of menu bar 1 whose name contains "Dock Sidebar")'; sleep 2; shot side-3-redocked
kill $pid; ls -la out; exit 0
