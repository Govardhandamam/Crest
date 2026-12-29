set -uo pipefail
common=(-project Crest.xcodeproj -configuration Debug -derivedDataPath "$RUNNER_TEMP/dd" ARCHS=arm64
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER= ENABLE_TESTABILITY=YES
  'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) CREST_TEST_FIXTURES')
if [ "$1" = mac ]; then common+=(-scheme Crest -destination 'platform=macOS,arch=arm64' CODE_SIGN_ENTITLEMENTS=)
else
  id=$(xcrun simctl list devices available | grep -E "iPhone 17 Pro \(" | grep -oE "[0-9A-F-]{36}" | tail -1)
  [ -n "$id" ] || id=$(xcrun simctl list devices available | grep iPhone | grep -oE "[0-9A-F-]{36}" | tail -1)
  common+=(-scheme CrestMobile -destination "platform=iOS Simulator,id=$id" -only-testing:CrestMobileTests)
fi
sw_vers -productVersion; xcodebuild -version | head -1; git log -1 --format='%h %s'
xcodebuild build-for-testing "${common[@]}" > build.log 2>&1 || { echo BUILDFAILED; grep -E "error:" build.log | sort -u | cut -c1-400 | head -40; tail -20 build.log; exit 1; }
for round in 1 2; do
  xcodebuild test-without-building "${common[@]}" -test-timeouts-enabled YES -default-test-execution-time-allowance 60 -maximum-test-execution-time-allowance 60 > test$round.log 2>&1
  echo "ROUND $round RAN"
done
# The results leave this machine sealed: only the thread that asked can open them.
mkdir out; for round in 1 2; do grep -vE "^(\s*$|20[0-9-]+ .*(CoreData|\[))" test$round.log | tail -c 3000000 > out/test$round.log; done
sleep 20; cp ~/Library/Logs/DiagnosticReports/*.ips out/ 2>/dev/null
tar czf out.tgz out; openssl rand -hex 32 > key
openssl enc -aes-256-cbc -pbkdf2 -in out.tgz -out out.enc -pass file:key
openssl pkeyutl -encrypt -pubin -inkey .app-tests/results.pub -in key -out key.enc
echo "SEALEDKEY $(base64 < key.enc | tr -d '\n')"
base64 < out.enc | tr -d '\n' | fold -w 4000 | sed 's/^/SEALED /'; echo
echo "SEALEDEND"
