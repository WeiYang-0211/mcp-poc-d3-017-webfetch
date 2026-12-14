#!/usr/bin/env bash
# D3-017: webfetch-llm 0.1.3 (console script webfetch-mcp)
set -euo pipefail
cd "$(dirname "$0")"
python3 -m venv .venv 2>/dev/null || true
. .venv/bin/activate
pip install -q "webfetch-llm==0.1.3"
echo "ready: . .venv/bin/activate && python poc.py"
