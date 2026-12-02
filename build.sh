#!/usr/bin/env bash
# 从引擎仓构建 MCP 单文件二进制并组装 npm 包。
#
#   ./build.sh                       # 用默认引擎路径 ~/AI_Projects/Mriter
#   MRITER_HOME=/path ./build.sh     # 指定引擎仓
#
# 前提：引擎仓有 packaging/mcp-server/（Python MCP）+ 已跑过 build.sh 灌好 _bundle。
# 产物：dist/mriter-mcp（单文件）→ bin/<platform>-<arch>/  → npm pack
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="${MRITER_HOME:-$HOME/AI_Projects/Mriter}"
VENV="${MBUILD_VENV:-/tmp/mbuild}"
PLAT="$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)"

[ -d "$REPO/packaging/mcp-server/mriter_mcp/_bundle" ] || {
  echo "引擎仓缺 packaging/mcp-server/mriter_mcp/_bundle —— 先在该仓跑 packaging/mcp-server/build.sh"; exit 1; }
[ -x "$VENV/bin/pyinstaller" ] || {
  echo "缺构建环境 $VENV：python3 -m venv $VENV && $VENV/bin/pip install pyinstaller"; exit 1; }

PYINSTALLER_CONFIG_DIR="${PYINSTALLER_CONFIG_DIR:-/tmp/pyi-config}" \
"$VENV/bin/pyinstaller" --onefile --name mriter-mcp --clean --noconfirm \
  --distpath "$HERE/dist" --workpath /tmp/pyi-work --specpath /tmp/pyi-spec \
  --paths "$REPO/packaging/mcp-server" \
  --add-data "$REPO/packaging/mcp-server/mriter_mcp/_bundle:mriter_mcp/_bundle" \
  --exclude-module tkinter --exclude-module unittest --exclude-module pydoc \
  "$REPO/packaging/cli/mcp.py"

mkdir -p "$HERE/bin/$PLAT"
cp "$HERE/dist/mriter-mcp" "$HERE/bin/$PLAT/mriter-mcp"
chmod +x "$HERE/bin/$PLAT/mriter-mcp"
echo "→ bin/$PLAT/mriter-mcp ($(du -h "$HERE/bin/$PLAT/mriter-mcp" | cut -f1))"
echo "下一步：npm pack && npm publish --access public"
