suite() {
  pointer move $CX $CY; begin; sleep 3; finish "$1 idle"
  begin; pointer scroll $CX $CY -900 3; pointer scroll $CX $CY 900 3; finish "$1 scroll-top"
  pointer scroll $CX $CY -900 0.5; shot $1-list
  begin; pointer scroll $CX $CY -1500 4; pointer scroll $CX $CY 1500 4; finish "$1 scroll-actions"
  begin; pointer roam $CX $CY 180 150 4; finish "$1 move"
  pointer scroll $CX $CY 9000 0.5
}
picked() {
  begin; at 140 740; finish "$1 pick"; shot $1-picked; pointer scroll $CX $CY -900 0.5
  begin; pointer scroll $CX $CY -1500 4; pointer scroll $CX $CY 1500 4; finish "$1 picked scroll-actions"
  begin; pointer roam $CX $CY 180 150 4; finish "$1 picked move"
}
looks() {
  shot $1-1open
  pointer move $((X+648)) $((Y+712)); sleep 1; pointer scroll $CX $CY -330 0.5; sleep 0.5; shot $1-2middle
  pointer move $((X+430)) $((Y+700)); sleep 1; shot $1-3hover
  pointer hold $((X+650)) $((Y+538)) $((X+140)) $((Y+500)); sleep 1; shot $1-3drag; pointer release $((X+140)) $((Y+500)); sleep 2; shot $1-3dropped; se 'keystroke "z" using command down'; sleep 2
  at 1036 280 2; shot $1-4square; at 1185 280 2
  pointer scroll $CX $CY -430 0.5; sleep 0.5; shot $1-5cut
  se 'keystroke "2" using control down'; sleep 3; pointer scroll $CX $CY 9000 0.5; sleep 1; shot $1-6space
  osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to not dark mode'; sleep 3; shot $1-7scheme
  osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to not dark mode'; sleep 2
  at 648 200 3; shot $1-8preset
  kill -USR2 $pid; sleep 0.4; echo "RESULT $1 looks"; cat probe.txt; pointer windows | grep " $pid " | sed 's/^/STEP /'
}
for a in $ORDER; do app="$PWD/$a/CrestNativeCore.app"
  if [ $PART = looks ]; then launch ""; looks $a
  else
    loads=(); launch ""
    [ $PART = loaded ] && for i in 1 2 3 4 5 6 7 8 9 10 11 12; do yes >/dev/null & loads+=($!); done
    kill -USR2 $pid; sleep 1; echo "RESULT $a open"; cat probe.txt; : > probe.txt
    [ $PART = loaded ] && { begin; at 1285 57 2; se 'click menu item "Customize Layout…" of menu 1 of menu item "Layout" of menu "View" of menu bar 1'; sleep 3; finish "$a reopen"; }
    suite $a; picked $a
    [ ${#loads[@]} -gt 0 ] && kill "${loads[@]}"
  fi
  kill $pid; wait $pid 2>/dev/null; sleep 3
done; exit 0
