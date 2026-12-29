swiftc -O -o other "$here/other.swift" || exit 1
launch windows; page red
key 'keystroke "n" using command down'; sleep 5; page green
echo "crest windows:"; osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get {name, position} of every window"
./other Other 500 250 & other=$!; ./other Source 900 420 & src=$!; sleep 3
front() { osascript -e "tell application \"System Events\" to set frontmost of (first process whose unix id is $1) to true"; sleep 1.5; }
raise() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to perform action \"AXRaise\" of (first window whose name starts with \"$1\")" >/dev/null 2>&1; sleep 1; }
put() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to set position of (first window whose name starts with \"$1\") to {$2, $3}" 2>&1; sleep 1; }
put red 40 60; put green 660 380
A=$(./pointer windows | awk -v p=$pid '$2==p' | grep "X = 40;\|X\" = 40" | head -1 | cut -d' ' -f1)
order() { echo "ORDER $VERSION $1"; ./pointer windows | tr -d '\n' | sed 's/}/}\n/g' | grep -E "^ *[0-9]+ ($pid|$other|$src) .* 0 " | awk -v c=$pid -v o=$other -v s=$src '{ who = $2==c ? "Crest" : $2==o ? "Other" : "Source"; x=$0; sub(/.*X[" ]*= */,"",x); sub(/;.*/,"",x); w=$0; sub(/.*Width[" ]*= */,"",w); sub(/[;}].*/,"",w); print "   ", who, "x", x, "w", w }'; }
reset() { osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $pid) to true"; front $pid; raise green; raise red; front $other; front $src; }
./pointer windows | head -12
for i in 1 2 3 4 5 6 7 8; do
  reset; [ $i = 1 ] && screencapture -x out/1-start.png
  hidden=yes; [ $i -gt 6 ] && hidden=no
  if [ $hidden = yes ]; then osascript -e "tell application \"System Events\" to set visible of (first process whose unix id is $pid) to false"; sleep 2; front $src; fi
  open -a "$app" "http://127.0.0.1:8810/blue"; sleep 5; order "$i hidden $hidden, Quick Window open"; [ $i -le 2 ] && screencapture -x "out/2-quick-$i.png"
  click peek-open-selected-space || click quick-window-open; sleep 4; order "$i hidden $hidden, kept"; [ $i -le 2 ] && screencapture -x "out/3-kept-$i.png"
  osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get {name, position} of every window"
  key 'keystroke "w" using command down'; sleep 2
done
kill $pid $other $src; exit 0
