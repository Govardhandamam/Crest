settings() { key 'keystroke "," using command down'; sleep 4; }
all() { state "$1"; shot "$1"; ./ax "$pid" dump | grep -iE "widget|software update|now playing" | head -30; }
off() { defaults write "com.pauldavis.crest.isolated.menu-$1" crest.sidebar-widgets.disabled-kind-identifiers -array crest.now-playing; }
media() { key 'keystroke "t" using command down'; sleep 2; key 'keystroke "googlechrome.github.io/samples/media-session/audio.html"'; key 'key code 36'; sleep 9; ./ax "$pid" state >/dev/null; sleep 2; ./pointer click 719 353; sleep 7; }
EXTRA="CREST_UPDATE_WIDGET_FIXTURE=available:0.5.99:599"
launch u-both; media; all u-both; ./ax "$pid" dump | grep -iE "deck|widget|now playing|update" ; click "Next Widget"; click "Next widget"; all u-next
EXTRA=
launch m-play; media; all m-play; ./ax "$pid" dump | grep -B2 -A25 -i "Now Playing"; click "Pause"; all m-paused; click "Mute"; all m-muted; click "Next Track"; sleep 3; all m-next; click "Play"; sleep 2; all m-again
key 'keystroke "t" using command down'; sleep 2; key 'keystroke "example.com"'; key 'key code 36'; sleep 6; all m-other; click "Compact"; sleep 1; all m-compact; click "Full"; sleep 1; click "Show Tab"; all m-shown; click "Hide Now Playing"; all m-hidden
launch m-settings; media; settings; click "Tabs"; sleep 2; ./pointer wheel 1200 700 -900; sleep 2; all m-on; click "sidebar-widget-crest.now-playing-toggle"; click "settings-switch-showsNowPlaying"; sleep 2; all m-off
off m-legacy; launch m-legacy; media; settings; click "Tabs"; sleep 2; ./pointer wheel 1200 700 -900; sleep 2; all m-legacy-settings
