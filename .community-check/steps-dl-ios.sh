# A link from another app opens a Quick Window, whose page opens empty windows.
[ -n "${server:-}" ] || { python3 "$here/server.py" >> web.log 2>&1 & server=$!; sleep 2; }
if [ $kind = iPhone ]; then tap() { ./pointer click $((759+$1)) $((138+$2)); sleep ${3:-3}; }
else tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }; fi
see() { echo "STATE $VERSION $kind $1"; grep ASK web.log | sort | uniq -c; ./ax "$sim" state | grep -iE "report|download|allow|save" | head; xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; find ~/Library/Developer/CoreSimulator/Devices/"$id" -name 'report*' -size +0 2>/dev/null | sed "s|.*/data|FILE |"; }
: > web.log
xcrun simctl openurl "$id" 'crest://open?url=http%3A%2F%2F127.0.0.1%3A8810%2Fbuttons'; sleep 10
for i in 1 2 3 4; do ./ax "$sim" state >/dev/null; sleep 4; click Open && break; done; for i in $(seq 40); do grep -q buttons web.log && break; sleep 1; done; sleep 6; see 1-quick
if [ $kind = iPhone ]; then dl="61 125"; pg="138 125"; fm="216 125"; else dl="392 318"; pg="593 318"; fm="394 379"; fi
tap $dl 7; see 2-download; tap $fm 5; see 3-form; tap $pg 7; see 4-page
