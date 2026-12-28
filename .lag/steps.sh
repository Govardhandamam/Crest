suite() {
  pointer move $CX $CY; begin; sleep 3; finish "$1 idle"
  begin; pointer scroll $CX $CY -1000 3; pointer scroll $CX $CY 1000 3; finish "$1 scroll-top-part"
  pointer scroll $CX $CY -900 0.5; [ -n "${2:-}" ] && shot $2-list
  begin; pointer scroll $CX $CY -1500 4; pointer scroll $CX $CY 1500 4; finish "$1 scroll-actions"
  begin; pointer roam $CX $CY 180 150 4; finish "$1 move-center"
  pointer scroll $CX $CY 9000 0.5
}
picked() {
  at 140 740; [ -n "${2:-}" ] && shot $2-picked
  pointer scroll $CX $CY -900 0.5
  begin; pointer scroll $CX $CY -1500 4; pointer scroll $CX $CY 1500 4; finish "$1 picked scroll-actions"
  begin; pointer roam $CX $CY 180 150 4; finish "$1 picked move-center"
  pointer scroll $CX $CY 9000 0.5
}
launch ""; shot open; suite base base; picked base base
pointer scroll $CX $CY -900 0.5; sample $pid 6 1 -file s.txt >/dev/null 2>&1 & sleep 0.5; pointer scroll $CX $CY -1500 3; pointer scroll $CX $CY 1500 3; sleep 6
gzip -c s.txt | base64 | tr -d '\n' | sed 's/^/STACKS /'; echo
kill $pid; sleep 2
launch "hover"; suite hover; picked hover; kill $pid; sleep 2
launch "nogeo,hover"; suite nogeo; picked nogeo; kill $pid; sleep 2
loads=(); for i in 1 2 3 4 5 6 7 8 9 10 11 12; do yes >/dev/null & loads+=($!); done
launch ""; suite loaded; picked loaded; kill $pid "${loads[@]}"
exit 0
