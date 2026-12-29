swiftc -o motion "$here/motion.swift"; ./motion
for k in reduceMotion reduceTransparency; do defaults write com.apple.universalaccess $k -bool false 2>&1; sudo -n defaults write "$HOME/Library/Preferences/com.apple.universalaccess" $k -bool false 2>&1; done
sudo -n chown "$(id -un)" "$HOME/Library/Preferences/com.apple.universalaccess.plist" 2>&1; killall cfprefsd; sleep 2; ./motion
launch side; page white
se 'click (first menu item of menu 1 of menu bar item "View" of menu bar 1 whose name contains "Hide Sidebar")'; sleep 2; ./pointer move 700 420; sleep 1
for i in 1 2 3; do
  record "show-$i" 3; ./pointer move $((X+3)) 420; sleep 0.1; ./pointer move $((X+1)) 424; wait $recorder; sleep 1; [ $i = 1 ] && shot side-floating
  record "side-$i" 4; ./pointer move 800 430; wait $recorder; sleep 1
done
launch peek; page red
for i in 1 2 3 4 5 6 7 8; do
  ./pointer peek $(./ax "$pid" find "peek link" | head -1); sleep 4; record "peek-$i" 3; click "peek-open-selected-space"; wait $recorder; page red
done
launch tabs; page red; page green; page blue
for i in 1 2 3; do record "switch-$i" 3; ./keys ctrltab 40; wait $recorder; sleep 1; done
kill $pid; exit 0
