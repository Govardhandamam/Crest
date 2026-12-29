set -uo pipefail
id=$(bash .app-tests/device.sh) || exit 1; echo "device $id"
common=(-project Crest.xcodeproj -configuration Debug -derivedDataPath "$RUNNER_TEMP/dd" ARCHS=arm64 CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER= ENABLE_TESTABILITY=YES
  'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) CREST_TEST_FIXTURES' -scheme CrestMobile -destination "platform=iOS Simulator,id=$id")
xcodebuild build-for-testing "${common[@]}" > build.log 2>&1 || { echo BUILDFAILED; grep -E "error:" build.log | sort -u | cut -c1-400 | head; exit 1; }
for t in testADownloadFromAnotherSiteFollowsThePagesAutomaticDownloadChoice testADownloadFromAnotherSiteFollowsThePagesAutomaticDownloadChoice testADownloadFromAnotherSiteFollowsThePagesAutomaticDownloadChoice; do
  xcodebuild test-without-building "${common[@]}" -only-testing:CrestMobileTests/MobileBrowserInteropTests/$t -test-iterations 15 > t.log 2>&1
  echo "== $t"; grep -E "PROBE|Test Case.*(passed|failed)|error:" t.log | cut -c1-260
done
