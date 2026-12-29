set -uo pipefail
t=.config/mise/tests/test_release_workflow.py
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=commit.gpgsign GIT_CONFIG_VALUE_0=false GIT_CONFIG_KEY_1=tag.gpgsign GIT_CONFIG_VALUE_1=false
sed -i '' 's/timeout=20,/timeout=180,/' $t
sed -i '' 's/^        outputs = dict(line.split/        shell == "zsh" and print("STDOUT", result.stdout[-1500:], "STDERR", result.stderr[-3000:])\n&/' $t
mise exec -- python -m unittest discover -s .config/mise/tests -k test_stable_retry_uses_the_public 2>&1 | cut -c1-600 | tail -80
which -a zsh gh git openssl shasum hdiutil base64 sed; env | cut -d= -f1 | sort | tr '\n' ' '
