swiftc -o motion "$here/motion.swift"
for k in reduceMotion reduceTransparency; do defaults write com.apple.universalaccess $k -bool false 2>&1; sudo -n defaults write "$HOME/Library/Preferences/com.apple.universalaccess" $k -bool false 2>&1; done
sudo -n chown "$(id -un)" "$HOME/Library/Preferences/com.apple.universalaccess.plist" 2>&1; killall cfprefsd; sleep 2; ./motion
peek() { at=$(./ax "$pid" find "$1" | head -1); echo "$1 at $at"; ./pointer peek $at; sleep "$2"; }
titles() { echo "TITLES $VERSION $1"; osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to get name of every window" 2>&1; }
launch edge; page links
echo "--- typing in a Peek, kept as a tab, typing on"; peek "form link" 4; ./pointer click 460 260; sleep 1; key 'keystroke "abc"'; sleep 1; record form 4; click peek-open-selected-space; sleep 1.5; key 'keystroke "def"'; wait $recorder; titles "typed abc, kept, typed def"; shot form
page links
echo "--- kept before it loaded"; peek "slow link" 1.5; shot slow-0; record slow 8; click peek-open-selected-space; wait $recorder; titles "slow"; shot slow-1
page links
echo "--- kept in the other Space"; peek "peek link" 4; click peek-space-picker; sleep 1.5; ./ax "$pid" menu | grep -v "|  " | tail -8; screencapture -x out/space-menu.png; record space 5; key 'key code 125'; sleep 0.3; key 'key code 125'; sleep 0.3; key 'key code 36'; wait $recorder; titles "other Space"; shot space-end
launch tabs; page red; page green; page blue; page white
record double 3; ./keys double 60; wait $recorder; sleep 1; titles "Tab twice"
record close-150 4; ./keys close 150; wait $recorder; sleep 1; titles "Tab, then W after 150 ms"; ./ax "$pid" dump | grep -E "AXSheet|Close" | head; shot close-150
key 'key code 53'; sleep 1; record close-400 4; ./keys close 400; wait $recorder; sleep 1; titles "Tab, then W after 400 ms"; shot close-400
grep -c "ASK /form" web.log; kill $pid; exit 0
