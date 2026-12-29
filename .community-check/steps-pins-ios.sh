# Points of the device's own screen, turned into points of the Mac's.
if [ $kind = iPhone ]; then tap() { ./pointer click $((759+$1)) $((138+$2)); sleep ${3:-3}; }
else tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }; fi
see() { xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; }
if [ $kind = iPhone ]; then
  tap 53 149 8; see 1-apple; ./ax "$sim" dump | grep -v "Volume\|Sleep" | cut -c1-150 | head -40
  ./pointer hold 762 600 1100 600; ./pointer release 1100 600; sleep 3; see 2-back
  tap 155 92; see 3-client
else
  tap 33 216 6; see 1-work-apple; tap 93 158; see 2-client-first; ./ax "$sim" dump | grep -v "Volume\|Sleep" | cut -c1-150 | head -40
fi
