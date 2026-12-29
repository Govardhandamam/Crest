swiftc -o motion "$here/motion.swift"
defaults write com.apple.universalaccess reduceMotion -bool false; sudo -n chown "$(id -un)" "$HOME/Library/Preferences/com.apple.universalaccess.plist" 2>&1; killall cfprefsd; sleep 2; ./motion
name=pins; defaults write "com.pauldavis.crest.isolated.pr-$name" crest.onboarding.completed -bool YES
open -n --env CREST_ISOLATED_SESSION=1 --env CREST_SUBSPACES_SESSION=1 --env CREST_ISOLATED_PERSISTENCE_ID="pr-$name" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args --crest-control-plane "--user-data-dir=$PWD/profile-$name" --no-first-run --no-default-browser-check --use-mock-keychain -ApplePersistenceIgnoreState YES; sleep 20
pid=$(pgrep -f "$app/Contents/MacOS/" | head -1); se 'set frontmost to true'; se "set position of window 1 to {$X, $Y}"; se "set size of window 1 to {$WW, $HH}"; sleep 2
win=$(./pointer windows | awk -v p=$pid '$2==p' | grep ' 0 {' | head -1 | awk '{print $1}')
state() { echo "STATE $VERSION $1"; ./ax "$pid" state | grep -E "Button.*SELECTED"; shot "$1"; }
pick() { click "$1" || click "Swift Programming Language" || ./ax "$pid" dump | grep -i "$1" | head -5; sleep 4; }
space() { key "keystroke \"$1\" using control down"; sleep 3; }
space 1; pick Apple; space 2; pick Swift.org
key 'keystroke "," using command down'; sleep 4; click settings-layout; sleep 5; screencapture -x out/11-editor.png; ./ax "$pid" dump | cut -c1-140 | grep -vE "AXGroup\|\|\|" | head -80
click "Tab Strip" || click tabStrip; sleep 4; screencapture -x out/12-strip.png; ./ax "$pid" dump | grep -iE "done|preset|apply" | cut -c1-140 | head; click Done; sleep 4
space 1; state 13-strip-work; space 2; state 14-strip-client
kill $pid; exit 0
