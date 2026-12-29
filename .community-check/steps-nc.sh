EXTRA="--load-extension=$here/notify-ext --disable-features=DisableLoadExtensionCommandLineSwitch"
ps -axo pid,comm | grep -iE "NotificationC|usernoted|donotdisturb" | grep -v grep; launchctl print gui/$(id -u) 2>/dev/null | grep -iE "notificationcenter|usernoted"; launchctl print-disabled gui/$(id -u) | grep -iE "notif|usernoted"
defaults read com.apple.ncprefs 2>/dev/null | head -20; ls -R ~/Library/DoNotDisturb 2>/dev/null | head; csrutil status
launchctl enable gui/$(id -u)/com.apple.notificationcenterui.agent; launchctl kickstart -k gui/$(id -u)/com.apple.notificationcenterui.agent; launchctl load -w /System/Library/LaunchAgents/com.apple.notificationcenterui.plist; sleep 5; pgrep -lx NotificationCenter
osascript -e 'display notification "hello" with title "plain"'; sleep 2; screencapture -x out/0-plain.png
launch notify; echo one > cmd; sleep 4; screencapture -x out/1-asked.png; ps -axo pid,comm | grep -iE "NotificationC|usernoted" | grep -v grep
log show --last 2m --style compact --predicate 'process == "usernoted" OR process == "NotificationCenter"' 2>/dev/null | grep -iE "crest|suppress|present|alert|mirror|share" | cut -c1-260 | tail -40
kill $pid; exit 0
