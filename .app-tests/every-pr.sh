set -uo pipefail
# The build and test steps a pull request would run, results sealed.
if [ "$1" = mac ]; then scheme=Crest; d='platform=macOS,arch=arm64'; else scheme=CrestMobile; d='generic/platform=iOS Simulator'; fi
date +"BUILD %T"
xcodebuild build-for-testing -project Crest.xcodeproj -scheme $scheme -configuration Release -destination "$d" -derivedDataPath "$RUNNER_TEMP/dd" \
  CODE_SIGNING_ALLOWED=NO ENABLE_TESTABILITY=YES 'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) CREST_TEST_FIXTURES' > build.log 2>&1 || { echo BUILDFAILED; grep -E "error:" build.log | sort -u | cut -c1-300 | head -20; exit 1; }
date +"BUILT %T"; mkdir out
for round in 1 2 broken; do
  dd="$RUNNER_TEMP/dd"; [ $round = broken ] && dd="$RUNNER_TEMP/none"
  GITHUB_STEP_SUMMARY=out/summary$round.md python3 .config/mise/tasks/ci/app-tests.py $1 "$dd" > test$round.log 2>&1; echo "ROUND $round EXIT $? $(date +%T)"
  grep -vE "^(\s*$|20[0-9-]+ .*(CoreData|\[))" test$round.log | tail -c 3000000 > out/test$round.log
done
tar czf out.tgz out; openssl rand -hex 32 > key
openssl enc -aes-256-cbc -pbkdf2 -in out.tgz -out out.enc -pass file:key
openssl pkeyutl -encrypt -pubin -inkey .app-tests/results.pub -in key -out key.enc
echo "SEALEDKEY $(base64 < key.enc | tr -d '\n')"
base64 < out.enc | tr -d '\n' | fold -w 4000 | sed 's/^/SEALED /'; echo
echo "SEALEDEND"
