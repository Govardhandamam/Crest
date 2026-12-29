set -uo pipefail
# As the pull request's own check builds, then the suite run from that build.
common=(-project Crest.xcodeproj -configuration Release -derivedDataPath "$RUNNER_TEMP/dd" CODE_SIGNING_ALLOWED=NO
  ENABLE_TESTABILITY=YES 'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) CREST_TEST_FIXTURES')
if [ "$1" = mac ]; then scheme=Crest; build='platform=macOS,arch=arm64'; run="$build"; only=CrestTests
else
  id=$(xcrun simctl list devices available | grep -E "iPhone 17 Pro \(" | grep -oE "[0-9A-F-]{36}" | tail -1)
  scheme=CrestMobile; build='generic/platform=iOS Simulator'; run="platform=iOS Simulator,id=$id"; only=CrestMobileTests
fi
sw_vers -productVersion; xcodebuild -version | head -1; git log -1 --format='%h %s'
date +"BUILD %T"; xcodebuild build-for-testing "${common[@]}" -scheme $scheme -destination "$build" > build.log 2>&1 || { echo BUILDFAILED; grep -E "error:" build.log | sort -u | cut -c1-400 | head -40; tail -20 build.log; exit 1; }
date +"BUILT %T"; for round in 1 2; do
  xcodebuild test-without-building "${common[@]}" -scheme $scheme -destination "$run" -only-testing:$only -test-timeouts-enabled YES -default-test-execution-time-allowance 60 -maximum-test-execution-time-allowance 60 > test$round.log 2>&1
  date +"ROUND $round RAN %T"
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
