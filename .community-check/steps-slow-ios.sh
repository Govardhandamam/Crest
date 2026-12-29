[ $kind = iPad ] && return
swiftc -O -o keys "$here/keys.swift" || true
[ -n "${server:-}" ] || { python3 "$here/server.py" >> web.log 2>&1 & server=$!; sleep 2; }
tap() { ./pointer click $((759+$1)) $((138+$2)); sleep ${3:-3}; }
film() { xcrun simctl io "$id" recordVideo --codec h264 --force "out/$kind-$1.mp4" & filming=$!; sleep 2; }
cut_() { sleep 1; kill -INT $filming; wait $filming; }
tap 53 149 10; tap 225 809 4; state 0-address
osascript -e 'tell application "Simulator" to activate' -e 'delay 1' -e 'tell application "System Events" to keystroke "127.0.0.1:8810/slowwhite"' -e 'delay 1' -e 'tell application "System Events" to key code 36'; sleep 14; state 1-slow
film slow; ./pointer click 1046 947; sleep 10; ./pointer click 1046 947; sleep 2; ./pointer click 1046 947; sleep 4; cut_; state 2-after; grep -c slow web.log
