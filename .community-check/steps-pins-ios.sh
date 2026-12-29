# Points of the device's own screen, turned into points of the Mac's.
if [ $kind = iPhone ]; then tap() { ./pointer click $((759+$1)) $((138+$2)); sleep ${3:-3}; }
else tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }; fi
see() { xcrun simctl io "$id" screenshot "out/$kind-$1.png" >/dev/null 2>&1; }
film() { xcrun simctl io "$id" recordVideo --codec h264 --force "out/$kind-$1.mp4" & filming=$!; sleep 2; }
cut_() { sleep 1; kill -INT $filming; wait $filming; }
if [ $kind = iPhone ]; then
  back() { tap 370 810; }; work() { tap 61 92; }; client() { tap 155 92; }; apple() { tap 53 149 ${1:-8}; }; swift() { tap 130 408 ${1:-8}; }
else
  back() { :; }; work() { tap 41 158; }; client() { tap 93 158; }; apple() { tap 33 216 ${1:-6}; }; swift() { tap 82 468 ${1:-6}; }
fi
apple; back; see 1-work-apple; client; see 2-client-first; swift; back; see 3-client-swift; work; see 4-work-again; client; see 5-client-again
apple; back; see 6-client-apple; work; see 7-work-after
if [ $kind = iPad ]; then client; film glide; swift 2; apple 2; swift 2; cut_; fi
