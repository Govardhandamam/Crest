settings() { key 'keystroke "," using command down'; sleep 4; }
all() { state "$1"; shot "$1"; ./ax "$pid" dump | grep -iE "widget|software update|now playing" | head -30; }
off() { defaults write "com.pauldavis.crest.isolated.menu-$1" crest.sidebar-widgets.disabled-kind-identifiers -array crest.now-playing; }
media() { key 'keystroke "t" using command down'; sleep 2; key 'keystroke "googlechrome.github.io/samples/media-session/audio.html"'; key 'key code 36'; sleep 9; ./ax "$pid" state >/dev/null; sleep 2; ./pointer click 719 353; sleep 7; }
menubar() { osascript -e 'tell application "System Events" to tell (first process whose unix id is '"$pid"') to click menu item "Customize Layout…" of menu 1 of menu item "Layout" of menu "View" of menu bar 1'; sleep 3; }
EXTRA="CREST_UPDATE_WIDGET_FIXTURE=available:0.5.99:599"
launch u-switch; media; click "Widget 1, Update Available"; all u-first; click "Skip This Version"; all u-skipped
launch u-wheel; media; ./pointer wheel 380 850 -200; sleep 2; all u-wheel; click "Widget 1, Update Available"; click "Hide Update"; all u-hidden
EXTRA=
launch x-tab; media; key 'keystroke "t" using command down'; sleep 2; key 'keystroke "example.com"'; key 'key code 36'; sleep 6; click "Show tab playing Snow Fight"; all x-tab; click "Hide Now Playing"; click "Hide"; all x-hide
launch x-corner; media; key 'keystroke "t" using command down'; sleep 2; key 'keystroke "example.com"'; key 'key code 36'; sleep 6; click "Compact"; sleep 1; ./pointer move 380 900; sleep 1; shot x-hover; state x-hover; click "Pause"; all x-compact; click "Show tab playing Snow Fight"; all x-back
launch x-private; key 'keystroke "n" using {command down, shift down}'; sleep 4; media; all x-private
launch x-editor; media; menubar; all x-editor
launch x-close; media; key 'keystroke "w" using command down'; sleep 3; all x-close
