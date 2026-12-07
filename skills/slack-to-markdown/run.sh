#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

# Always run through uv: it builds a cached env from requirements.txt on first
# use, so no .venv or pip step can go stale or miss a package. The exporter
# keeps the caller's cwd, so a relative --output-dir lands where you ran it
command -v uv >/dev/null || { echo "slack-to-markdown needs uv: https://docs.astral.sh/uv/" >&2; exit 1; }

# Load local .env if it exists
if [ -f "$DIR/.env" ]; then
    set -a
    source "$DIR/.env"
    set +a
fi

exec uv run --quiet --no-project --with-requirements "$DIR/requirements.txt" python3 "$DIR/scripts/export_slack.py" "$@"
