launch reload; page red; sleep 2; ./ax "$pid" state | grep -iE "reload|stop" ; ./ax "$pid" dump | grep -iE "reload" | head
b() { ./ax "$pid" find "Reload" | head -1; }; at=$(b); echo "button $at"; shot 1-rest
record quick 7; ./pointer click $at; sleep 2; ./pointer click $at; sleep 0.25; ./pointer click $at; sleep 3; wait $recorder; shot 2-after-quick
page slow; sleep 5; at=$(b); echo "button $at"; record slow 13; ./pointer click $at; sleep 7; ./pointer click $at; sleep 1.2; shot 3-loading; ./pointer click $at; sleep 3; wait $recorder; shot 4-stopped
record key 9; key 'keystroke "r" using command down'; sleep 7; wait $recorder; ./ax "$pid" state | grep -iE "reload|stop"
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do ./pointer click $at; sleep 0.2; done; sleep 9; shot 5-many
kill $pid; defaults write com.apple.universalaccess reduceMotion -bool true; sleep 1; pid=; launch calm; page slow; sleep 5; at=$(b); record calm 8; ./pointer click $at; sleep 6; wait $recorder
kill $pid; exit 0
