[ $kind = iPad ] && return
mkdir -p Fade.app; xcrun -sdk iphonesimulator swiftc -parse-as-library -O -target arm64-apple-ios26.0-simulator -o Fade.app/Fade "$here/fade.swift" || return
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>check.fade</string><key>CFBundleExecutable</key><string>Fade</string><key>CFBundleName</key><string>Fade</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleVersion</key><string>1</string><key>CFBundleShortVersionString</key><string>1</string><key>UILaunchScreen</key><dict/><key>MinimumOSVersion</key><string>26.0</string></dict></plist>' > Fade.app/Info.plist
codesign --force --sign - Fade.app; xcrun simctl install "$id" Fade.app; xcrun simctl launch "$id" check.fade; sleep 2
xcrun simctl io "$id" recordVideo --codec h264 --force out/fade.mp4 & filming=$!; sleep 2
for c in 71 201; do for r in 175 285 395 505 615 725; do ./pointer click $((759+c)) $((138+r)); sleep 1.4; done; done; kill -INT $filming; wait $filming; echo "SAY fade done"
