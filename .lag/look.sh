set -uo pipefail
here="$PWD/.lag"; cd "$RUNNER_TEMP"; sw_vers | head -2; sysctl -n machdep.cpu.brand_string hw.ncpu
for a in before after; do ditto -x -k $a/CrestSmoke.zip $a; xattr -cr $a/CrestNativeCore.app; done
swiftc -O -o pointer "$here/pointer.swift"; export PATH="$PWD:$PATH"
defaults write com.pauldavis.crest.isolated.lag crest.onboarding.completed -bool YES
X=40; Y=40; W=1360; H=860
shot() { screencapture -x -R$X,$Y,$W,$H "$1.png"; sips -s format jpeg -s formatOptions 60 "$1.png" --out "$1.jpg" >/dev/null; echo "SHOT $1 $(base64 -i "$1.jpg" | tr -d '\n')"; }
at() { pointer click $((X+$1)) $((Y+$2)); sleep ${3:-1}; }
cpu() { ps -Ao pid,cputime,comm | awk -v p="$pid" '$1==p||/WindowServer/{split($2,t,":"); s=t[1]*60+t[2]; if($1==p)a=s; else w=s} END{printf "%.2f %.2f",a,w}'; }
begin() { sleep 1; kill -USR1 $pid; sleep 0.1; c0=$(cpu); }
finish() { c1=$(cpu); kill -USR2 $pid; sleep 0.4; echo "RESULT $1"; echo "$c0 $c1" | awk '{printf "CPU app=%.2fs windowserver=%.2fs\n",$3-$1,$4-$2}'; cat probe.txt; : > probe.txt; }
launch() {
  n=$((${n:-0}+1)); defaults write com.pauldavis.crest.isolated.lag$n crest.onboarding.completed -bool YES
  : > probe.txt
  exe="$app/Contents/MacOS/CrestNativeCore"
  CREST_LAG_PROBE="$PWD/probe.txt" CREST_LAG_FIX="$1" CREST_ISOLATED_SESSION=1 CREST_ISOLATED_PERSISTENCE_ID=lag$n CREST_USE_IN_MEMORY_CREDENTIALS=1 "$exe" -ApplePersistenceIgnoreState YES >native.log 2>&1 &
  pid=$!; sleep 14; kill -0 $pid || echo 'error dead'; tail -4 native.log | sed 's/^/error log /'
  se() { osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid)" -e "$1" -e 'end tell' 2>&1 | tail -1; }
  se 'set frontmost to true'; se "set position of window 1 to {$X, $Y}"; se "set size of window 1 to {$W, $H}"; sleep 1
  se 'click menu item "Customize Layout…" of menu 1 of menu item "Layout" of menu "View" of menu bar 1'; sleep 3; : > probe.txt; }
CX=$((X+640)); CY=$((Y+560))
. "$here/steps.sh"
