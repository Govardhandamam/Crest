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
ev() { kill -USR2 $pid; sleep 0.4; echo "RESULT $1"; cat probe.txt; : > probe.txt; }
editor() { se 'click menu item "Customize Layout…" of menu 1 of menu item "Layout" of menu "View" of menu bar 1'; sleep 3; }
looks() {
  at 1285 57 2; at 100 344 5; shot $1-0window; editor; shot $1-1open
  pointer scroll $CX $CY -330 0.5; pointer move $((X+1100)) $((Y+700)); sleep 1; shot $1-2middle
  kill -INFO $pid; sleep 2; shot $1-3second; ev "$1 second"
  kill -WINCH $pid; sleep 2; shot $1-4first; ev "$1 first"
  for i in 1 2 3 4 5 6; do kill -INFO $pid; sleep 0.15; kill -WINCH $pid; sleep 0.1; done; sleep 2; shot $1-5first; ev "$1 many"
  for i in 1 2 3; do kill -WINCH $pid; sleep 0.02; kill -INFO $pid; sleep 0.05; done; sleep 2; shot $1-6second; ev "$1 more"
  kill -WINCH $pid; sleep 1; pointer scroll $CX $CY -2500 0.5; sleep 1; kill -INFO $pid; sleep 1; pointer scroll $CX $CY 9000 0.3; pointer scroll $CX $CY -330 0.4; pointer move $((X+1100)) $((Y+700)); sleep 2; shot $1-7second; ev "$1 back"
  begin; sleep 3; finish "$1 still"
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
