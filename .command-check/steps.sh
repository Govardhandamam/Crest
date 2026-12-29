seen start; menus start; ls "$app/Contents/Helpers" | sed 's/^/HELPER /'
go t example.com "new tab example.com"
go l example.org "open location example.org"
press "back button" browser-back-control
press "forward button" browser-forward-control
grep -iE "reload|copy-url" now | sed 's/^/BUTTON /'
press "reload button" reload-control
press "copy link button" browser-address-copy-url 1; clip
menus page
appmenu "About CrestNativeCore"; shot about
key "close about" 'keystroke "w" using command down'
appmenu "Settings…"; shot settings
press "agents pane" settings-agents; shot agents
press "agents on" agents-enabled
grep -E "AXCheckBox|AXSwitch" now | sed 's/^/SWITCH /'
for space in $(grep -E "AXCheckBox|AXSwitch" now | grep -v agents-enabled | sed -E 's/^[A-Za-z]+ //' | tr ' ' '~' | sort -u); do name=$(echo "$space" | tr '~' ' '); press "switch $name" "${name##*|}" 1; done
shot agents-on
key "close settings" 'keystroke "w" using command down'
if [ "$VERSION" = after ]; then python3 "$here/agent.py" "$app/Contents/Helpers/crest-browser" "$pid" 2>&1 | cut -c1-3500; seen "after agent"; shot after-agent; fi
pick File "New Quick Window" 4
key "quick: settings keys" 'keystroke "," using command down' 3
key "close it" 'keystroke "w" using command down'
menus quick
key "close quick" 'keystroke "w" using command down' 3
key "close last window" 'keystroke "w" using {command down, shift down}' 3
menus none
key "no window: settings keys" 'keystroke "," using command down' 4; shot nowindow
key "close settings" 'keystroke "w" using command down'
key "window again" 'keystroke "n" using command down' 4
pick Page "Translate Page" 4; shot translate
