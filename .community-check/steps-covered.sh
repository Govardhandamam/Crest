swiftc -O -o other "$here/other.swift" || exit 1
launch covered; page vis; shot 1-open
says() { echo "STATE $1"; tr -d "\000" < web.log | grep SAY | tail -4; }
src_se() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $src)" "$@" -e 'end tell' 2>&1 | tail -1; }
back() { for i in 1 2 3 4 5 6 7 8 9 10; do screencapture -x "out/$1-back-$i.png"; done; sleep 2; screencapture -x "out/$1-settled.png"; says "$1 back"; }
./other Source 0 0 & src=$!; sleep 2; src_se -e 'set position of window 1 to {0, 25}' -e 'set size of window 1 to {3000, 2000}'; sleep 20; says covered; screencapture -x -o -l$win out/2-covered-window.png; kill $src; back 2
for s in 15 240; do ./other Source 0 0 & src=$!; sleep 2; src_se -e 'set value of attribute "AXFullScreen" of window 1 to true'; sleep $s; says "desktop $s"; screencapture -x "out/3-$s-away.png"; screencapture -x -o -l$win "out/3-$s-window.png"
  osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $pid) to true"; back "4-$s"; kill $src; sleep 3; done
osascript -e 'tell application "System Events" to key code 126 using control down'; sleep 3; screencapture -x out/5-mission.png
kill $pid; exit 0
