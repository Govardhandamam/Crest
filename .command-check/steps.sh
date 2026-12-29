hold() { front; ./ax "$pid" frame; ./ax "$pid" hold "$2" h.png ${3:-} ${4:-} | sed 's/^/   /'; sleep 3; ./ax "$pid" frame; seen "HOLD $1"; shot "$1"; }
seen start
go t "example.com/?tab=one" "tab, first page"
go l "example.com/?tab=two" "tab, second page"
go l "example.com/?tab=three" "tab, third page"
hold back-escape browser-back-control
hold back-click browser-back-control 0 click
hold forward-click browser-forward-control 0 click
hold back-drag browser-back-control 0
hold forward-drag browser-forward-control 0
hold back-drag-last browser-back-control 1
