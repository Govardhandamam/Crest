set -uo pipefail
t=.config/mise/tests/test_release_workflow.py
n=test_stable_retry_uses_the_public_installers_build_after_another_channel_advances
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=commit.gpgsign GIT_CONFIG_VALUE_0=false GIT_CONFIG_KEY_1=tag.gpgsign GIT_CONFIG_VALUE_1=false
one() { s=$(date +%s); mise exec -- python -m unittest discover -s .config/mise/tests -k $n > one.log 2>&1; r=$?; echo "$1 EXIT $r SECONDS $(( $(date +%s) - s ))"; tail -3 one.log | cut -c1-300; }
one first; one second; one third
# Where the time goes: each command of the script with its clock.
sed -i '' 's/timeout=20,/timeout=180,/; s/\[shell, "-c", script\]/[shell, "-c", ("zmodload zsh\/datetime; PS4=\x27+\$EPOCHREALTIME \x27; set -x; " if shell == "zsh" else "") + script]/' $t
sed -i '' 's/^        outputs = dict(line.split/        shell == "zsh" and open("\/tmp\/trace.log", "a").write(result.stderr)\n&/' $t
one traced
python3 - <<'P'
import re
p=None
for l in open("/tmp/trace.log"):
    m=re.match(r"\+(\d+\.\d+) (.*)",l)
    if m:
        if p and float(m[1])-p[0]>1.5: print("SLOW %.1f"%(float(m[1])-p[0]), p[1][:200])
        p=(float(m[1]),m[2])
P
mise exec -- python -m unittest discover -s .config/mise/tests 2>&1 | tail -4
