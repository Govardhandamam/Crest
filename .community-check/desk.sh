set -uo pipefail
root="$PWD"; o="$RUNNER_TEMP/desk"; mkdir -p "$o" "$RUNNER_TEMP/out"; here="$RUNNER_TEMP/check/.community-check"
export CREST_ISOLATED_SESSION=1 CREST_USE_IN_MEMORY_CREDENTIALS=1 CREST_DESKTOP_COMPARISON=1
(cd CrestCore && mise exec -- dotnet publish src/CrestCore.Native -c Release -r osx-arm64 --artifacts-path "$o/dotnet" -o "$o/core" "-p:CrestPython=$(which python3)" && mise exec -- dotnet build ../CrestDesktop/devhost -c Release -o "$o/bridge") > "$o/dotnet.log" 2>&1 || { tail -20 "$o/dotnet.log"; exit 1; }
(cd CrestDesktop/ui && mise exec -- npm ci --no-audit --no-fund) > "$o/npm.log" 2>&1 || { tail -20 "$o/npm.log"; exit 1; }
sed -n '/Checks/q;p' /dev/null
(cd CrestDesktop/ui && mise exec -- npm run typecheck && mise exec -- npm run lint && mise exec -- npm run format:check && mise exec -- npm run lint:test) > "$o/lint.log" 2>&1; echo "STATE checks exit $?"; tail -12 "$o/lint.log"
mise exec -- dotnet "$o/bridge/CrestDesktop.DevHost.dll" --core "$o/core/CrestCore.Native.dylib" --port 8899 --origin http://127.0.0.1:5173 > "$o/bridge.log" 2>&1 &
(cd CrestDesktop/ui/app && mise exec -- ../node_modules/.bin/vite --host 127.0.0.1 --port 5173 --strictPort) > "$o/vite.log" 2>&1 &
(cd "$RUNNER_TEMP" && python3 "$here/server.py") > "$o/web.log" 2>&1 &
mkdir "$o/pw"; cd "$o/pw"; mise -C "$root" exec -- npm i --no-audit --no-fund playwright@1.57.0 > npm.log 2>&1; mise -C "$root" exec -- npx --prefix "$o/pw" playwright install chromium > pw.log 2>&1 || tail -5 pw.log
cp "$here/desk.mjs" .; sleep 5; mise -C "$root" exec -- node "$o/pw/desk.mjs" "$RUNNER_TEMP/out"; tail -5 "$o/bridge.log" "$o/vite.log"
kill $(jobs -p); exit 0
