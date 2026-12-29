launch downloads
look() { echo "STATE $VERSION $1"; tail -4 web.log | grep ASK; find ~/Downloads "$PWD" -name 'report*' 2>/dev/null | sed "s|^|FILE |"; ./pointer windows | tr -d '\n' | sed 's/}/}\n/g' | grep -c "^ *[0-9]* $pid " | sed 's/^/crest windows /'; ./ax "$pid" state | grep -iE "window (opened|refused)|plain page|written page|report|download|allow" | head -12; screencapture -x "out/$1.png"; }
quick() { open -a "$app" "http://127.0.0.1:8810/buttons"; sleep 6; }
echo "--- control: in a tab"; page buttons; look 1-tab; click Download; sleep 6; look 2-tab-download
rm -f ~/Downloads/report*; echo "--- Quick Window"; open -a Finder; sleep 2; quick; look 3-quick; click Download || ./ax "$pid" dump | grep -i button | tail -30; sleep 8; look 4-quick-download
click "Blank then page"; sleep 6; look 5-quick-page
echo "--- written page"; se 'set frontmost to true'; key 'keystroke "w" using command down'; sleep 2; open -a Finder; sleep 1; quick; click Written; sleep 5; look 6-quick-written
cat web.log | grep ASK; kill $pid; exit 0
