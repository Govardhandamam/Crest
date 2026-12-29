set -uo pipefail
git apply checks/.app-tests/every-pr.patch
head -5 ~/.zshenv /etc/zshenv 2>/dev/null
mise run --skip-tools test:scripts 2>&1 | tail -15 | cut -c1-300
