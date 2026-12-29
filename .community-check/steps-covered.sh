swiftc -O -o other "$here/other.swift" || exit 1
launch covered; page red; shot 1-open; screencapture -x -o -l$win out/2-window-open.png
cover() { ./other Source 0 0 & src=$!; sleep 2; osascript -e "tell application \"System Events\" to tell (first process whose unix id is $src)" -e 'set position of window 1 to {0, 25}' -e 'set size of window 1 to {3000, 2000}' -e 'end tell'; sleep "$1"; ./pointer windows | awk -v p=$pid -v s=$src '$2==p||$2==s' | cut -c1-160; }
for s in 5 60; do cover $s; screencapture -x "out/3-$s-covered.png"; screencapture -x -o -l$win "out/4-$s-window-while-covered.png"
  kill $src; for i in 1 2 3 4 5 6 7 8; do python3 -c 'import time;print(time.time())'; screencapture -x -R$X,$Y,$WW,$HH "out/5-$s-back-$i.png"; done; sleep 2; shot 6-$s-settled; done
se 'set value of attribute "AXMinimized" of window 1 to true'; sleep 20; screencapture -x -o -l$win out/7-minimised.png; se 'set value of attribute "AXMinimized" of window 1 to false'; sleep 3; shot 8-restored
kill $pid; exit 0
