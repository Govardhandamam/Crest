launch focus; page links
at=$(./ax "$pid" find "form link" | head -1); ./pointer peek $at; sleep 4; box=$(./ax "$pid" find "box" | head -1); echo "box $box"; ./pointer click $box; sleep 1; key 'keystroke "abc"'; sleep 1; shot typed-1
record typed 4; click peek-open-selected-space; sleep 1.5; key 'keystroke "def"'; wait $recorder; shot typed-2
echo "TITLES $VERSION"; osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get name of every window"; echo "form loads: $(grep -c 'ASK /form' web.log)"; kill $pid; exit 0
