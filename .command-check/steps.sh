hold() { front; ./ax "$pid" hold "$2" h.png ${3:-} | sed 's/^/   /'; sips -Z 1100 -s format jpeg -s formatOptions 55 h.png --out h.jpg >/dev/null; echo "SHOT $VERSION-$1 $(base64 -i h.jpg | tr -d '\n')"; sleep 4; seen "HOLD $1"; }
seen start
go t "example.com/?tab=one" "tab, first page"
go l "example.com/?tab=two" "tab, second page"
hold tab-back browser-back-control
front; echo "   $(./ax "$pid" press "Learn more" option)"; sleep 7; seen "PEEK open"; shot peek
echo "   $(./ax "$pid" press "Domains")"; sleep 6; seen "PEEK second page"
hold peek-back browser-back-control 0
shot peek-went-back
hold peek-forward browser-forward-control 0
shot peek-went-forward
key "close the Peek" 'keystroke "w" using command down' 3
hold tab-back-after browser-back-control 0
hold tab-forward-after browser-forward-control
# A pass is the Peek's own page in both menus, and the tab where it was.
shot end
