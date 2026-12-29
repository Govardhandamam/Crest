set -uo pipefail
sw_vers -productVersion; sysctl -n machdep.cpu.brand_string hw.memsize hw.ncpu; system_profiler SPDisplaysDataType | grep -iE "chipset|metal|type" | head
xcodebuild -version | head -1
xcrun simctl list runtimes -j | python3 -c 'import json,sys
for r in json.load(sys.stdin)["runtimes"]: print("RUNTIME", r["identifier"], r["version"], r["isAvailable"], [d["name"] for d in r["supportedDeviceTypes"]][:4])'
xcrun swiftc -swift-version 5 -parse-as-library .app-tests/svg.swift -o svg 2>/dev/null || xcrun swiftc -swift-version 5 .app-tests/svg.swift -o svg && ./svg .app-tests/svg.js 2>&1 | grep -v ProcessSuspension
python3 - <<'P'
import importlib.util as u, sys
s = u.spec_from_file_location("a", ".app-tests/app-tests.py"); m = u.module_from_spec(s); sys.modules["a"] = m; s.loader.exec_module(m)
print("DESTINATION", m.APPS["ios"].destination())
P
