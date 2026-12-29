name=pins; defaults write "com.pauldavis.crest.isolated.pr-$name" crest.onboarding.completed -bool YES
open -n --env CREST_ISOLATED_SESSION=1 --env CREST_SUBSPACES_SESSION=1 --env CREST_ISOLATED_PERSISTENCE_ID="pr-$name" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args --crest-control-plane "--user-data-dir=$PWD/profile-$name" --no-first-run --no-default-browser-check --use-mock-keychain -ApplePersistenceIgnoreState YES; sleep 20
pid=$(pgrep -f "$app/Contents/MacOS/" | head -1); se 'set frontmost to true'; se "set position of window 1 to {$X, $Y}"; se "set size of window 1 to {$WW, $HH}"; sleep 2
state() { echo "STATE $VERSION $1"; ./ax "$pid" state | grep -iE "Apple|Swift.org|GitHub|SELECTED"; shot "$1"; }
pick() { click "$1" || ./ax "$pid" dump | grep -i "$1" | head -5; sleep 3; }
space() { key "keystroke \"$1\" using control down"; sleep 3; }
./ax "$pid" dump | sed -n 1,90p; shot 0-start
space 1; state 1-work; pick Apple; state 2-work-apple
space 2; state 3-client-first; pick Swift.org; state 4-client-swift
space 1; state 5-back-in-work
space 2; state 6-client-again; pick Apple; state 7-client-apple
space 1; state 8-work-after-client-apple
kill $pid; exit 0
