[ $kind = iPhone ] && { xcrun simctl shutdown "$id"; continue; }
tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }
see() { xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; }
tap 33 216 6; tap 93 158; tap 82 468 6; see 1-client
tap 207 1122 5; tap 373 506 4; tap 412 292 5; see 3-editor
tap 514 201 4; tap 745 170 5; tap 500 107 6; see 4-bar-swift; tap 33 107 6; see 5-bar-apple; tap 500 107 6; see 6-bar-swift-again
