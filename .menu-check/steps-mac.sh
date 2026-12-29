settings() { key 'keystroke "," using command down'; sleep 4; }
all() { state "$1"; shot "$1"; ./ax "$pid" dump | grep -iE "widget|software update|now playing" | head -30; }
off() { defaults write "com.pauldavis.crest.isolated.menu-$1" crest.sidebar-widgets.disabled-kind-identifiers -array crest.now-playing; }
media() { key 'keystroke "t" using command down'; sleep 2; key 'keystroke "googlechrome.github.io/samples/media-session/audio.html"'; key 'key code 36'; sleep 9; ./ax "$pid" state >/dev/null; sleep 2; ./pointer click 719 353; sleep 7; }
menubar() { osascript -e 'tell application "System Events" to tell (first process whose unix id is '"$pid"') to click menu item "Customize Layout…" of menu 1 of menu item "Layout" of menu "View" of menu bar 1'; sleep 3; }
EXTRA="CREST_UPDATE_WIDGET_FIXTURE=available:0.5.99:599"
launch u-wheel; media; ./pointer wheel 380 850 -200; sleep 2; all u-wheel; click "Widget 1, Update Available"; click "Hide Update"; all u-hidden
launch u-wheel2; media; ./pointer wheel 380 850 -200; sleep 2; all u-wheel2; click "Widget 1, Update Available"; click "Hide Update"; all u-hidden
