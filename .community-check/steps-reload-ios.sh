if [ $kind = iPhone ]; then tap() { ./pointer click $((759+$1)) $((138+$2)); sleep ${3:-3}; }
else tap() { ./pointer click $(python3 -c "print(815+$1*.7627, 151+$2*.7627)"); sleep ${3:-3}; }; fi
film() { xcrun simctl io "$id" recordVideo --codec h264 --force "out/$kind-$1.mp4" & filming=$!; sleep 2; }
cut_() { sleep 1; kill -INT $filming; wait $filming; }
[ $kind = iPhone ] && tap 53 149 10 || tap 33 216 10
state 1-page; ./ax "$sim" dump | grep -iE "reload|stop" | cut -c1-160 | sed 's/^/  RL /'
at=$(./ax "$sim" find Reload | head -1); echo "STATE reload at ${at:-nowhere}"
if [ -n "$at" ]; then film quick; ./pointer click $at; sleep 4; ./pointer click $at; sleep 0.3; ./pointer click $at; sleep 4; cut_; state 2-after
xcrun simctl spawn "$id" defaults write com.apple.Accessibility ReduceMotionEnabled -bool YES; sleep 2; film calm; ./pointer click $at; sleep 4; cut_; fi
