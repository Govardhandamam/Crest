EXTRA="--load-extension=$here/notify-ext --disable-features=DisableLoadExtensionCommandLineSwitch"
launchctl load -w /System/Library/LaunchAgents/com.apple.notificationcenterui.plist 2>&1; launchctl kickstart -k gui/$(id -u)/com.apple.notificationcenterui.agent; sleep 4
launch notify
nc() { pgrep -x NotificationCenter | head -1; }
look() { screencapture -x "out/$1.png"; echo list > cmd; sleep 2; echo "STATE $VERSION $1"; tr -d "\000" < web.log | grep SAY | tail -${2:-6}; }
post() { echo "$1" > cmd; sleep "${2:-3}"; }
press() { at=$(./ax "$(nc)" find "$1" | head -1); echo "press $1 at ${at:-nowhere}"; [ -n "$at" ] && { ./pointer click $at; sleep 2; }; }
look 1-start; post one; look 2-first; post two; look 3-second-while-asked
./pointer move 1700 85; sleep 1; ./pointer move 1730 90; sleep 1.5; ./ax "$(nc)" dump | cut -c1-200 | sed 's/^/  NC /' | head -40; look 4-pointed
press Options; ./ax "$(nc)" dump | grep -i allow | cut -c1-200 | sed 's/^/  NC /'; screencapture -x out/4b-options.png; press "${CHOICE:-Allow}"; look 5-answered 8
post three; look 6-third 8; ./pointer move 700 950; sleep 7; post four 2; look 7-fourth 8
[ "${CHOICE:-Allow}" = Allow ] && { ./pointer click 1650 90; sleep 3; look 8-clicked 8; echo "clear one" > cmd; sleep 3; look 9-cleared 6; }
log show --last 6m --style compact --predicate 'subsystem == "com.apple.UserNotifications"' 2>/dev/null | grep -iE "crest" | grep -iE "requesting|requested|Adding notification" | cut -c1-230 | tail -14 | sed 's/^/  LOG /'
kill $pid; exit 0
