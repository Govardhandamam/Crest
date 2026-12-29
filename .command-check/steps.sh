hold() { front; ./ax "$pid" frame; ./ax "$pid" hold "$2" h.png ${3:-} ${4:-} | sed 's/^/   /'; sleep 3; ./ax "$pid" frame; seen "HOLD $1"; shot "$1"; }
seen start
go t "example.com/?tab=one" "tab, first page"
go l "example.com/?tab=two" "tab, second page"
go l "example.com/?tab=three" "tab, third page"
hold back-escape browser-back-control
hold back-slow browser-back-control 0
hold forward-slow browser-forward-control 0
hold back-last-slow browser-back-control 1
hold forward-last-slow browser-forward-control 1
hold back-jump browser-back-control 0 jump
hold forward-jump browser-forward-control 0 jump
hold back-last-jump browser-back-control 1 jump
