#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "================================================"
echo " Unitree SDK Python + UV Verify Script"
echo "================================================"

echo ">>> 1/2 安装依赖"
uv sync
echo "<<< OK"

echo ">>> 2/2 运行测试"
uv run pytest -q
echo "<<< OK"
