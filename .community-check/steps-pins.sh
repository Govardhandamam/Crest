swiftc -o motion "$here/motion.swift"
defaults write com.apple.universalaccess reduceMotion -bool false; sudo -n chown "$(id -un)" "$HOME/Library/Preferences/com.apple.universalaccess.plist" 2>&1; killall cfprefsd; sleep 2; ./motion
name=pins; defaults write "com.pauldavis.crest.isolated.pr-$name" crest.onboarding.completed -bool YES
open -n --env CREST_ISOLATED_SESSION=1 --env CREST_SUBSPACES_SESSION=1 --env CREST_ISOLATED_PERSISTENCE_ID="pr-$name" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args --crest-control-plane "--user-data-dir=$PWD/profile-$name" --no-first-run --no-default-browser-check --use-mock-keychain -ApplePersistenceIgnoreState YES; sleep 20
pid=$(pgrep -f "$app/Contents/MacOS/" | head -1); se 'set frontmost to true'; se "set position of window 1 to {$X, $Y}"; se "set size of window 1 to {$WW, $HH}"; sleep 2
win=$(./pointer windows | awk -v p=$pid '$2==p' | grep ' 0 {' | head -1 | awk '{print $1}')
state() { echo "STATE $VERSION $1"; ./ax "$pid" state | grep -E "Button.*SELECTED"; shot "$1"; }
pick() { click "$1" || click "Swift Programming Language" || ./ax "$pid" dump | grep -i "$1" | head -5; sleep 4; }
space() { key "keystroke \"$1\" using control down"; sleep 3; }
space 1; state 1-work; pick Apple; state 2-work-apple
space 2; state 3-client-first; pick Swift.org; state 4-client-swift
space 1; state 5-back-in-work; space 2; state 6-client-again
echo "--- the highlight moving to a shared pin"; record glide 6; click Apple; sleep 1.5; click "Swift Programming Language" || click Swift.org; sleep 1.5; wait $recorder; state 7-after-glide
echo "--- a second window"; key 'keystroke "n" using command down'; sleep 5; state 8-second-window; key 'keystroke "w" using {command down, shift down}'; sleep 3; space 2
echo "--- the Space manager"; key 'keystroke "s" using {command down, option down}'; sleep 5; state 9-manager; ./ax "$pid" state | sed -n 1,60p; key 'key code 53'; sleep 3
echo "--- another layout"; key 'keystroke "," using command down'; sleep 5; screencapture -x out/10-settings.png; ./ax "$pid" dump | grep -iE "settings-|layout|strip|top bar" | cut -c1-150 | head -40
kill $pid; exit 0
