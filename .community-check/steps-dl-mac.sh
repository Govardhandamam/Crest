launch downloads
asks() { echo "STATE $VERSION $1"; tr -d "\000" < web.log | grep ASK | sort | uniq -c; find ~/Downloads "$PWD" -name 'report*' 2>/dev/null | sed 's/^/FILE /'; ./pointer windows | awk -v p=$pid '$2==p' | grep -c . | sed 's/^/crest windows /'; ./ax "$pid" state | grep -iE "window (opened|refused)|plain page|Shared file|report" | head -8; screencapture -x "out/$1.png"; }
fresh() { rm -f ~/Downloads/report*; : > web.log; }
echo "--- control: in a tab"; page buttons; click Download; sleep 5; asks 1-tab-asks; key 'key code 36'; sleep 4; asks 2-tab-saved; key 'keystroke "w" using command down'; sleep 2
echo "--- Quick Window"; fresh; open -a Finder; sleep 2; open -a "$app" "http://127.0.0.1:8810/buttons"; sleep 6; asks 3-quick; click Download; sleep 6; asks 4-quick-after; key 'key code 36'; sleep 4; asks 5-quick-saved
click "Send form"; sleep 5; asks 6-quick-form; click "Blank then page"; sleep 6; asks 7-quick-page
key 'keystroke "w" using command down'; sleep 2
echo "--- Peek"; fresh; page plain; ./pointer peek $(./ax "$pid" find "peek link" | head -1); sleep 5; asks 8-peek; click Download; sleep 6; asks 9-peek-after; key 'key code 36'; sleep 4; asks 10-peek-saved
click "Blank then page"; sleep 6; asks 11-peek-page
kill $pid; exit 0
