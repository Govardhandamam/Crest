hold() { front; ./ax "$pid" frame; ./ax "$pid" hold "$2" h.png ${3:-} ${4:-} | sed 's/^/   /'; sleep 3; ./ax "$pid" frame; seen "HOLD $1"; shot "$1"; }
slip() { front; echo "SLIP $1"; ./ax "$pid" frame; ./ax "$pid" slip "$2" ${3:-0} | sed 's/^/   /'; sleep 2; ./ax "$pid" frame; seen "AFTER SLIP $1"; }
seen start
grep -i "AXButton" now | head -20
go t "example.com/?tab=one" "tab, first page"
go l "example.com/?tab=two" "tab, second page"
go l "example.com/?tab=three" "tab, third page"
hold back-escape browser-back-control
hold back-slow browser-back-control 0
hold forward-slow browser-forward-control 0
hold back-jump browser-back-control 0 jump
hold forward-jump browser-forward-control 0 jump
slip back browser-back-control
slip forward browser-forward-control
slip reload reload-control
slip toggle browser-sidebar-toggle
shot after-slips
slip empty-strip browser-back-control -42
click back browser-back-control
click reload reload-control
shot end
