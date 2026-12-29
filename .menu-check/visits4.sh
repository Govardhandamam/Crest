# Do tabs a launch brings back leave History alone? Made-up pages from a server on this machine.
set -uo pipefail
here="$PWD/.menu-check"; w="$RUNNER_TEMP/w"; mkdir -p "$w"; cd "$w"; : > web.log
case "${KIND:-$APP}" in
published|old) gh release download "$TAG" --dir dl --pattern 'Installer-*.dmg'; mkdir -p mnt; hdiutil attach -nobrowse -readonly -quiet -mountpoint mnt dl/*.dmg; ditto mnt/Crest.app Crest.app; app="$w/Crest.app"; flags=() ;;
webkit) ditto -x -k "$RUNNER_TEMP/CrestSmoke.zip" .; app="$w/CrestNativeCore.app"; flags=() ;;
chromium) ditto -x -k "$RUNNER_TEMP/CrestChromium.zip" .; app="$w/Crest Check.app"; flags=(--crest-control-plane "--user-data-dir=$w/profile" --no-first-run --no-default-browser-check --use-mock-keychain) ;;
esac
xattr -cr "$app"; name=visits; f="$HOME/Library/Application Support/Crest/ControlPlane/Isolated/$(printf %s $name | shasum -a 256 | cut -d' ' -f1)"; mkdir -p "$f"
python3 -c "import lzma,shutil,sys; shutil.copyfileobj(lzma.open(sys.argv[1]), open(sys.argv[2], 'wb'))" "$here/normal.sqlite.xz" "$f/session.sqlite"
python3 "$here/server.py" web.log & server=$!
tell() { osascript -e 'tell application "System Events" to '"$1"' of (first process whose unix id is '"$pid"')' 2>/dev/null; }
key() { osascript -e 'tell application "System Events" to set frontmost of (first process whose unix id is '"$pid"') to true' -e "tell application \"System Events\" to $1"; }
shot() { screencapture -x "$1.png"; sips -Z 1100 -s format jpeg -s formatOptions 50 "$1.png" --out "$1.jpg" >/dev/null; echo "SHOT $APP-$1 $(base64 -i "$1.jpg" | tr -d '\n')"; }
launch() { defaults write "com.pauldavis.crest.isolated.$name" crest.onboarding.completed -bool YES
  open -n --env CREST_ISOLATED_SESSION=1 --env "CREST_ISOLATED_PERSISTENCE_ID=$name" --env CREST_USE_IN_MEMORY_CREDENTIALS=1 "$app" --args ${flags[@]+"${flags[@]}"} -ApplePersistenceIgnoreState YES
  for _ in $(seq 60); do pid=$(pgrep -f "^$app/Contents/MacOS/" | head -1); [ -n "$pid" ] && [ -n "$(tell 'get subrole of windows')" ] && break; sleep 1; done; sleep 3
  if tell 'get subrole of windows' | grep -q AXDialog; then echo "  asked to reopen, answer: ${1:-Reopen}"; if [ "${1:-}" = "Don't" ]; then osascript -e 'tell application "System Events" to tell (first process whose unix id is '"$pid"') to click (first button of window 1 whose name starts with "Don")' >/dev/null; else key 'key code 36'; fi; fi
  sleep 25; }
quit() { key 'keystroke "q" using command down'; for _ in $(seq 40); do kill -0 "$pid" 2>/dev/null || { sleep 2; return; }; sleep 1; done; echo "FAIL did not quit"; shot stuck; pkill -9 -f "^$app/Contents"; sleep 2; }
force() { pkill -9 -f "^$app/Contents"; sleep 3; }
go() { key "keystroke \"http://127.0.0.1:8123/$1\""; sleep 1; key 'key code 36'; sleep 5; }
tab() { key 'keystroke "t" using command down'; sleep 3; go "$1"; }
v() { python3 "$here/visits.py" "$f" web.log "$@"; }
echo "=== $APP $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")"
swiftc -O -o pointer "$here/pointer.swift"
second() { python3 "$here/server.py" web.log 8124 & other=$!; sleep 1; echo "  site is up: $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8124/probe)"; }
down() { kill $other; wait $other 2>/dev/null; echo "  site is down: $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8124/probe)"; : > web.log; }
asked() { local n; n=$(grep -c "^$1\$" web.log); [ "$n" -gt 0 ] && echo "PASS $2: $1 asked for $n times" || echo "FAIL $2: $1 was not asked for"; : > web.log; }
key2() { key 'keystroke "t" using command down'; sleep 3; key "keystroke \"http://127.0.0.1:8124/$1\""; sleep 1; key 'key code 36'; sleep 5; }
again() { shot "$1-reload"; ./pointer click 1368 564; sleep 8; asked "$2" "$1, Try Again"; shot "$1-again"
  key 'keystroke "l" using command down'; sleep 1; key "keystroke \"http://127.0.0.1:8124/$2\""; sleep 1; key 'key code 36'; sleep 8; asked "$2" "$1, address and Return"; shot "$1-address"; }
second; launch; key2 golf; asked golf "opened"; quit
for r in 1 2; do echo "=== site down as Crest starts, round $r"; down; launch; shot start$r-down; second; key 'keystroke "r" using command down'; sleep 8; asked golf "start $r, Reload"; again start$r golf; quit; done
echo "=== site down while Crest runs"; launch; down; key2 hotel; shot run-down; second; key 'keystroke "r" using command down'; sleep 8; asked hotel "running, Reload"; again run hotel
echo "=== a loaded page whose site goes down, then Reload twice"; down; key 'keystroke "r" using command down'; sleep 5; shot loaded-down; second; key 'keystroke "r" using command down'; sleep 8; asked hotel "loaded page, Reload"; shot loaded-back; quit
kill $server $other; echo DONE; exit 0
