#!/usr/bin/env bash
# Fetch karpathy/llm-council at a reviewed commit and run it on a question file.
set -euo pipefail

[ $# -eq 1 ] && [ -f "$1" ] || { echo "usage: council.sh <question-file>" >&2; exit 2; }
command -v uv >/dev/null 2>&1 || { echo "error: uv is required (https://docs.astral.sh/uv/)" >&2; exit 1; }

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
QUESTION="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
COMMIT="92e1fccb1bdcf1bab7221aa9ed90f9dc72529131"
DIR="${LLM_COUNCIL_DIR:-$HOME/.cache/llm-council}"

if [ "$(git -C "$DIR" rev-parse HEAD 2>/dev/null || true)" != "$COMMIT" ]; then
  mkdir -p "$DIR"
  git -C "$DIR" init -q
  git -C "$DIR" fetch -q --depth 1 https://github.com/karpathy/llm-council.git "$COMMIT"
  git -C "$DIR" checkout -q --detach FETCH_HEAD
fi

# In a cloud session the network proxy adds the real key to requests, so the
# app only needs a placeholder to send.
export OPENROUTER_API_KEY="${OPENROUTER_API_KEY:-set-by-proxy}"
exec uv run --quiet --project "$DIR" python "$HERE/council.py" "$DIR" "$QUESTION"
