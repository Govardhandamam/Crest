[ $kind = iPhone ] && { xcrun simctl shutdown "$id"; continue; }
tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }
see() { xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; }
tap 33 216 6; tap 93 158; tap 82 468 6; see 1-client
tap 203 57 3; see 2-menu; tap 600 1150 2
tap 207 1122 5; tap 373 506 4; see 3-appearance
xy() { python3 -c "print(815+$1*.7627, 151+$2*.7627)"; }
./pointer drag $(xy 540 1000) $(xy 540 300); sleep 3; see 4-appearance; ./pointer drag $(xy 540 1000) $(xy 540 300); sleep 3; see 5-appearance
