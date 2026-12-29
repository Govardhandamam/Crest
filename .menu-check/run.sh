# Moves a made-up 0.14.0 library to a newer published Crest, goes back, and updates again.
set -uo pipefail
here="$PWD/.menu-check"; w="$RUNNER_TEMP/w"; mkdir -p "$w"; cd "$w"; bad=0
no() { echo "FAIL $*"; bad=1; }
get() { gh release download "$1" --dir "dl-$2" --pattern 'Installer-*.dmg' || exit 1; mkdir -p mnt "$2"; hdiutil attach -nobrowse -readonly -quiet -mountpoint mnt dl-$2/Installer-*.dmg; ditto mnt/Crest.app "$2/Crest.app"; hdiutil detach -quiet mnt
  echo "APP $2 $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$2/Crest.app/Contents/Info.plist") build $(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$2/Crest.app/Contents/Info.plist")"; }
get "$OLD" old; get "$NEW" new
folder() { echo "$HOME/Library/Application Support/Crest/ControlPlane/Isolated/$(printf %s "$1" | shasum -a 256 | cut -d' ' -f1)"; }
setup() { f=$(folder "$1"); rm -rf "$f"; mkdir -p "$f"; python3 -c "import lzma,shutil,sys; shutil.copyfileobj(lzma.open(sys.argv[1]), open(sys.argv[2], \"wb\"))" "$here/$2.sqlite.xz" "$f/session.sqlite"; defaults write "com.pauldavis.crest.isolated.$1" crest.onboarding.completed -bool YES; name=$1; }
start() { open -n --env CREST_ISOLATED_SESSION=1 --env "CREST_ISOLATED_PERSISTENCE_ID=$name" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$w/$1/Crest.app" --args -ApplePersistenceIgnoreState YES; }
pidof_() { pgrep -f "^$w/$1/Crest.app/Contents/MacOS/" | head -1; }
windows() { osascript -e 'tell application "System Events" to count windows of (first process whose unix id is '"$1"')' 2>/dev/null; }
launch() { local t0=$SECONDS n; start "$1"; for _ in $(seq 120); do pid=$(pidof_ "$1"); [ -n "$pid" ] && n=$(windows "$pid") && [ "${n:-0}" -gt 0 ] && break; sleep 1; done
  [ -n "${pid:-}" ] && [ "${n:-0}" -gt 0 ] || no "$name: $1 showed no window"; echo "  $name: $1 showed a window after $((SECONDS - t0)) s"; sleep 15
  echo "  memory $(ps -axo rss,command | grep "$w/$1/Crest.app" | grep -v grep | awk '{ s += $1 } END { print int(s/1024) " MB in " NR " processes" }')"; }
front() { osascript -e 'tell application "System Events" to set frontmost of (first process whose unix id is '"$pid"') to true' -e "tell application \"System Events\" to $1"; }
quit() { front 'keystroke "q" using command down'; for _ in $(seq 40); do kill -0 "$pid" 2>/dev/null || { sleep 2; return; }; sleep 1; done; no "$name: did not quit"; kill -9 "$pid"; sleep 2; }
shot() { screencapture -x "$1.png"; sips -Z 1100 -s format jpeg -s formatOptions 50 "$1.png" --out "$1.jpg" >/dev/null; echo "SHOT $1 $(base64 -i "$1.jpg" | tr -d '\n')"; }
see() { python3 "$here/check.py" "$1" "$f" --save "$2.json"; }
same() { echo "COMPARE $1 -> $2"; python3 "$here/check.py" same "$1.json" "$2.json" || { [ "${3:-}" = expected ] || no "$1 and $2 differ"; }; }
whole() { for d in "$f"/Library/*.sqlite "$f/session.sqlite"; do [ -f "$d" ] && echo "  $(basename "$d") $(sqlite3 "$d" 'pragma quick_check' | head -1)"; done; }
newtab() { front 'keystroke "t" using command down'; sleep 3; front "keystroke \"example.com/?$1\""; sleep 1; front 'key code 36'; sleep 8; }
has() { grep -q "example.com/?$2" "$1.json" && echo "  PASS $1 holds $2" || no "$1 lacks $2"; }

sample_() { for p in $(pgrep -f "^$w/$1/Crest.app/Contents/MacOS/"); do echo "  SAMPLE $1 $p"; sample "$p" 2 -mayDie 2>/dev/null | sed -n '/Call graph/,/Total number/p' | head -45; done; }
look() { shot "$1"; osascript -e 'tell application "System Events" to get {name, role description, subrole, size} of windows of (first process whose unix id is '"$pid"')'; osascript -e 'tell application "System Events" to get value of static texts of entire contents of window 1 of (first process whose unix id is '"$pid"')' 2>/dev/null | cut -c1-400; }
for v in old new; do
echo "=== $v: visits after restarts"
setup "sync-visit$v" normal; launch $v; newtab one; newtab two; quit
for i in 1 2 3; do [ $v = old ] && k=older || k=show; see $k visit-$v-$i >/dev/null; python3 -c "import json,sys; print('  VISITS', sys.argv[1], [x for x in json.load(open(sys.argv[1]+'.json'))['visits'].values() if 'example.com/?' in x[0]])" visit-$v-$i; launch $v; quit; done
echo "=== $v: forced stops in use"
setup "sync-use$v" normal; launch $v; look use-$v-0
for i in 1 2 3; do newtab kill$i; sleep 3; pkill -9 -f "^$w/$v/Crest.app/Contents"; sleep 3; [ $v = old ] && k=older || k=show; see $k use-$v-$i >/dev/null; has use-$v-$i kill$i
ps -axo pid,ppid,command | grep -i "$w" | grep -v grep | cut -c1-160
launch $v; look use-$v-$i; [ "$(pgrep -f "^$w/$v/Crest.app" | wc -l)" -gt 2 ] || sample_ $v; done; quit
done
ls "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -i crest | sed 's/^/CRASH /'
[ $bad = 0 ] && echo "RESULT PASS" || { echo "RESULT FAIL"; exit 1; }
