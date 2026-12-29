screen() { screencapture -x "out/$1.png"; }
windows() { echo "WINDOWS $VERSION $1"; osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get {name, position} of every window" 2>&1; ./pointer windows | awk -v p=$pid '$2==p' | grep -c ' 0 {'; }
visit() { key 'keystroke "l" using command down'; sleep 1; key "keystroke \"127.0.0.1:8810/$1\""; sleep 0.5; key 'key code 36'; sleep 6; ./ax "$pid" state > /dev/null; echo "READ $VERSION $2: $(./ax "$pid" state | grep -oE "Signed (in|out)" | sort | uniq -c | tr '\n' ' ')"; }
private() { key 'keystroke "n" using {command down, shift down}'; sleep 5; }
place() { se "set position of window 1 to {$1, $2}"; se 'set size of window 1 to {900, 640}'; sleep 1; }
spaces() { echo "SPACES $VERSION $1"; ./ax "$pid" dump | grep -oE "Private( [0-9]+)?(\||,|$)" | sort | uniq -c; }
launch private; windows start
private; place 40 60; visit signin "private A, signs in"; windows "one private"; screen 1-first
private; windows "asked for a second"; place 960 260; visit who "second ask, not signed in there"; screen 2-second; spaces two
visit signin "second signs in too"
echo "--- close the front private window"; key 'keystroke "w" using {command down, shift down}'; sleep 4; windows "one closed"; visit who "what is left"; screen 3-closed
key 'keystroke "w" using {command down, shift down}'; sleep 4; private; place 40 60; visit who "a new one after both closed"; screen 4-reopened
echo "--- keep a popup from a private window"; at=$(./ax "$pid" find "open popup" | head -1); echo "button $at"; ./pointer click $at; sleep 6; windows "popup open"; screen 5-popup; ./ax "$pid" dump | grep -iE "peek-|quick-|Open in" | head -12
click "peek-open-selected-space" || click "quick-window-open"; sleep 5; windows "popup kept"; screen 6-popup-kept
cat web.log; kill $pid; ls out; exit 0
