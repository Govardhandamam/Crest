EXTRA="--load-extension=$here/notify-ext --disable-features=DisableLoadExtensionCommandLineSwitch"
launch notify
nc() { pgrep -x NotificationCenter | head -1; }
look() { ./ax "$(nc)" dump 2>/dev/null | grep -vE "^ *AX(Group|ScrollArea)\|\|\|" | cut -c1-170 | sed 's/^/  NC /' | head -30; screencapture -x "out/$1.png"; echo list > cmd; sleep 2; echo "STATE $VERSION $1"; tr -d "\000" < web.log | grep SAY | tail -8; }
post() { echo "$1" > cmd; sleep "${2:-3}"; }
press() { p="$(nc)"; for n in "$@"; do at=$(./ax "$p" find "$n" | head -1); echo "press $n at ${at:-nowhere}"; [ -n "$at" ] && { ./pointer click $at; sleep 2; }; done; }
look 1-start
post one; look 2-first
post two; look 3-second-while-asked
b=$(./ax "$(nc)" dump | grep -iE "AXGroup.*(Crest|notification)|Notifications" | head -1); echo "banner $b"
xy=$(echo "$b" | grep -oE '\([-0-9., ()]+\)$' | tr -d '(),' | awk '{print $1+$3/2, $2+$4/2}'); [ -n "$xy" ] && ./pointer move $xy; sleep 1
look 4-pointed
press Options "${CHOICE:-Allow}"; look 5-answered
post three; look 6-third
post four; look 7-fourth
log show --last 6m --style compact --predicate 'subsystem == "com.apple.UserNotifications"' 2>/dev/null | grep -iE "crest" | grep -iE "authoriz|Adding notification|grant" | cut -c1-230 | tail -14 | sed 's/^/  LOG /'
kill $pid; exit 0
