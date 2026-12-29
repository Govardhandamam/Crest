# A link from another app opens a Quick Window, whose page opens empty windows.
[ -n "${server:-}" ] || { python3 "$here/server.py" > web.log 2>&1 & server=$!; sleep 2; }
see() { echo "STATE $VERSION $kind $1"; tr -d "\000" < web.log | grep ASK | sort | uniq -c; ./ax "$sim" state | grep -iE "window (opened|refused)|plain page|Shared file|report|download|allow|open" | head -20; xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; }
file() { find ~/Library/Developer/CoreSimulator/Devices/"$id" -name 'report*' -size +0 2>/dev/null | sed "s|.*/data|FILE |"; }
: > web.log
xcrun simctl openurl "$id" 'crest://open?url=http%3A%2F%2F127.0.0.1%3A8810%2Fbuttons'; sleep 10; ./ax "$sim" state >/dev/null; sleep 4
click Open; sleep 8; ./ax "$sim" state >/dev/null; sleep 3; see 1-quick
./ax "$sim" dump | grep -iE "button|text|web" | head -40
click Download; sleep 6; see 2-download; file
for b in Download Allow Save; do click "$b" 2 >/dev/null && { sleep 5; echo "pressed second $b"; break; }; done; see 3-saved; file
click "Send form"; sleep 5; see 4-form
click "Blank then page"; sleep 6; see 5-page
./ax "$sim" dump | grep -iE "button" | head -60
