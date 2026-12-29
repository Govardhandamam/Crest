[ $kind = iPhone ] && { xcrun simctl shutdown "$id"; continue; }
tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }
see() { xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; }
tap 33 216 6; tap 93 158; tap 82 468 6; see 1-client
tap 207 1122 5; see 2-settings; ./ax "$sim" dump | grep -iE "layout|appearance|look|settings|done" | cut -c1-160 | head -40
for w in "Appearance" "Look and Feel" "customize-window-layout" "Layout"; do click "$w" && { see "3-$(echo $w | tr -d ' ')"; echo "PRESSED $w"; ./ax "$sim" dump | grep -E "AXButton|AXStaticText" | cut -c1-140 | head -50; }; done
