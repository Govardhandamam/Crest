one() { launch "$1"
  begin; pointer scroll $CX $CY -900 2; pointer scroll $CX $CY 900 2; finish "${1:-base} top"
  pointer scroll $CX $CY -900 0.5; sleep 0.5; shot "$(echo ${1:-base} | tr , -)"
  begin; pointer scroll $CX $CY -1500 4; pointer scroll $CX $CY 1500 4; finish "${1:-base} actions"
  kill $pid; wait $pid 2>/dev/null; sleep 3; }
one ""; for v in $SET; do one "$v"; done; exit 0
