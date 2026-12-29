set -uo pipefail
here="$PWD/.menu-check"; cd "$RUNNER_TEMP"; ditto -x -k MenuCheck.zip products
runtime=$(xcrun simctl list runtimes -j | python3 -c 'import json,sys; r=[x for x in json.load(sys.stdin)["runtimes"] if x["isAvailable"] and x["platform"]=="iOS"]; print(sorted(r,key=lambda x:[int(p) for p in x["version"].split(".")])[-1]["identifier"])')
run=$(find products -name "*.xctestrun" | head -1); app=$(find "$PWD/products" -maxdepth 4 -name "*.app" | grep -v Runner | head -1); echo "$app"; bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
mkdir -p /tmp/menu out; : > /tmp/menu/web.log; python3 "$here/server.py" /tmp/menu/web.log & sleep 1
{
dev=$(xcrun simctl create "$DEVICE" "$MODEL" "$runtime"); xcrun simctl boot "$dev"; xcrun simctl bootstatus "$dev" >/dev/null
answers() { while :; do [ -f /tmp/menu/ask ] && { what=$(cat /tmp/menu/ask); rm /tmp/menu/ask; sleep 2;
  [ "$what" = launch ] && { xcrun simctl install "$dev" "$app"; xcrun simctl terminate "$dev" "$bundle"; xcrun simctl launch "$dev" "$bundle" -crest.onboarding.completed YES; sleep 10; }
  data=$(xcrun simctl get_app_container "$dev" "$bundle" data)
  { echo "stores:"; find "$data" -type d -path "*WebsiteDataStore/*" -maxdepth 8 | grep -oE "WebsiteDataStore/[0-9A-Fa-f-]{36}$" | sort -u
    echo "library spaces: $(f=$(find "$data" -name spaces.sqlite | grep -v recovery | head -1); sqlite3 "$f" "select kind, count(*) from library_entry group by kind" | tr '\n' ' ')"
    for w in keep/a keep/b keep/c keep/d keep/e keep/f keep/g; do echo "$w in files: $(grep -rlaF "$w" "$data" 2>/dev/null | sed "s|$data||" | tr '\n' ' ')"; done; } > /tmp/menu/part; mv /tmp/menu/part /tmp/menu/answer; }; sleep 1; done; }
answers & watcher=$!
while read -r name steps; do [ -z "$name" ] && continue
  nl=$'\n'; steps="${steps//@@/$nl}"; o="$PWD/out/$name"; mkdir -p "$o"
  TEST_RUNNER_OUT="$o" TEST_RUNNER_STEPS="$steps" xcodebuild test-without-building -xctestrun "$run" -destination "id=$dev" < /dev/null > "$o/x.log" 2>&1 || { echo "FAILED"; grep -E "error|rror:" "$o/x.log" | head -8; }
  echo "=== $name"; cat "$o/log.txt"
  for f in "$o"/*.png; do [ -f "$f" ] && sips -Z 1100 -s format jpeg -s formatOptions 60 "$f" --out "${f%.png}.jpg" >/dev/null && rm "$f"; done
done < "$here/steps-$DEVICE.txt"
kill $watcher; cat /tmp/menu/web.log
cp ~/Library/Logs/DiagnosticReports/Crest*.ips out/
} > out/all.log 2>&1
tar czf out.tgz out; openssl rand -hex 32 > key; openssl enc -aes-256-cbc -pbkdf2 -in out.tgz -out out.enc -pass file:key
openssl pkeyutl -encrypt -pubin -inkey "$here/../.app-tests/results.pub" -in key -out key.enc
echo "SEALEDKEY $(base64 < key.enc | tr -d '\n')"; base64 < out.enc | tr -d '\n' | fold -w 4000 | sed 's/^/SEALED /'; echo; echo SEALEDEND; exit 0
