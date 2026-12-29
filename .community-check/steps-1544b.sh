launch downloads
asks() { echo "ASKS $1: $(grep -c 'ASK /file' web.log) for the file"; find ~/Downloads "$PWD" -name 'report*' 2>/dev/null | sed 's/^/FILE /'; screencapture -x "out/$1.png"; }
echo "--- control: in a tab"; page buttons; click Download; sleep 5; asks 1-tab-asks; key 'key code 36'; sleep 4; asks 2-tab-saved; ./ax "$pid" state | grep -iE "report|sheet" | head
key 'keystroke "w" using command down'; sleep 2
echo "--- Quick Window"; open -a Finder; sleep 2; open -a "$app" "http://127.0.0.1:8810/buttons"; sleep 6; asks 3-quick; click Download; sleep 6; asks 4-quick-after; click Download; sleep 6; asks 5-quick-again; ./ax "$pid" state | grep -iE "window (opened|refused)|report"
key 'keystroke "w" using command down'; sleep 2
echo "--- Peek"; page plain; ./pointer peek $(./ax "$pid" find "peek link" | head -1); sleep 5; asks 6-peek; click Download; sleep 6; asks 7-peek-after; ./ax "$pid" state | grep -iE "window (opened|refused)|report"
kill $pid; exit 0
