settings() { key 'keystroke "," using command down'; sleep 4; }
all() { state "$1"; shot "$1"; ./ax "$pid" dump | grep -iE "widget|software update|now playing" | head -30; }
off() { defaults write "com.pauldavis.crest.isolated.menu-$1" crest.sidebar-widgets.disabled-kind-identifiers -array crest.now-playing; }
media() { key 'keystroke "t" using command down'; sleep 2; key 'keystroke "googlechrome.github.io/samples/media-session/audio.html"'; key 'key code 36'; sleep 9; ./ax "$pid" state >/dev/null; sleep 2; click "Play"; sleep 5; }
for f in checking available downloading automatic-downloading automatic-ready ready failed; do EXTRA="CREST_UPDATE_WIDGET_FIXTURE=$f:0.5.99:599"; launch u-$f; all u-$f; done
EXTRA="CREST_UPDATE_WIDGET_FIXTURE=available:0.5.99:599"
launch u-skip; click "Skip This Version"; sleep 2; all u-skip
launch u-get; click "Download Update"; sleep 2; all u-get
launch u-hide; click "Hide Update"; sleep 2; all u-hide
launch u-both; media; all u-both; click "Next Widget"; all u-next
EXTRA="CREST_UPDATE_WIDGET_FIXTURE=ready:0.5.99:599"; launch u-restart; click "Restart and Update"; sleep 2; all u-restart
EXTRA=
launch m-play; media; all m-play; click "Pause"; all m-paused; click "Mute"; all m-muted; click "Next Track"; sleep 2; all m-next
key 'keystroke "t" using command down'; sleep 2; key 'keystroke "example.com"'; key 'key code 36'; sleep 6; all m-other; click "Show Tab"; all m-shown; click "Hide Now Playing"; all m-hidden
launch m-settings; media; settings; ./ax "$pid" dump | grep -iE "row|button" | head -40; click "Tabs"; sleep 2; all m-settings
off m-legacy; launch m-legacy; media; all m-legacy; settings; click "Tabs"; sleep 2; all m-legacy-settings; defaults read com.pauldavis.crest.isolated.menu-m-legacy crest.sidebar-widgets.disabled-kind-identifiers
