swiftc -O -o other "$here/other.swift" || exit 1
launch heavy; sleep 8; shot 1-open
says() { echo "STATE $1"; tr -d "\000" < web.log | grep SAY | tail -4; }
src_se() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $src)" "$@" -e 'end tell' 2>&1 | tail -1; }
back() { for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do screencapture -x "out/$1-back-$i.png"; done; sleep 2; screencapture -x "out/$1-settled.png"; says "$1 back"; }

for s in 20 200; do ./other Source 0 0 & src=$!; sleep 2; src_se -e 'set value of attribute "AXFullScreen" of window 1 to true'; sleep $s; says "desktop $s"; screencapture -x "out/3-$s-away.png"; screencapture -x -o -l$win "out/3-$s-window.png"
  osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $pid) to true"; back "4-$s"; kill $src; sleep 3; done
osascript -e 'tell application "System Events" to key code 126 using control down'; sleep 3; screencapture -x out/5-mission.png
kill $pid; exit 0
