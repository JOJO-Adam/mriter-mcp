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
# 跨平台：CI 在 windows-latest 上 uname 返回 MINGW*，显式给 win32-x64。
PLAT="${MBUILD_PLAT:-$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)}"
IS_WIN=0; case "$PLAT" in win32*|windows*) IS_WIN=1;; esac
# PyInstaller --add-data 分隔符：POSIX 用 ':'，Windows 用 ';'
SEP=":"; [ "$IS_WIN" = 1 ] && SEP=";"
BIN="mriter-mcp"; [ "$IS_WIN" = 1 ] && BIN="mriter-mcp.exe"
VENV_BIN="$VENV/bin/pyinstaller"; [ "$IS_WIN" = 1 ] && VENV_BIN="$VENV/Scripts/pyinstaller.exe"

[ -d "$REPO/packaging/mcp-server/mriter_mcp/_bundle" ] || {
  echo "引擎仓缺 packaging/mcp-server/mriter_mcp/_bundle —— 先在该仓跑 packaging/mcp-server/build.sh"; exit 1; }
[ -x "$VENV/bin/pyinstaller" ] || {
  echo "缺构建环境 $VENV：python3 -m venv $VENV && $VENV/bin/pip install pyinstaller"; exit 1; }

PYINSTALLER_CONFIG_DIR="${PYINSTALLER_CONFIG_DIR:-/tmp/pyi-config}" \
"$VENV_BIN" --onefile --name mriter-mcp --clean --noconfirm \
  --distpath "$HERE/dist" --workpath /tmp/pyi-work --specpath /tmp/pyi-spec \
  --paths "$REPO/packaging/mcp-server" \
  --add-data "$REPO/packaging/mcp-server/mriter_mcp/_bundle${SEP}mriter_mcp/_bundle" \
  --exclude-module tkinter --exclude-module unittest --exclude-module pydoc \
  "$REPO/packaging/cli/mcp.py"

mkdir -p "$HERE/bin/$PLAT"
cp "$HERE/dist/$BIN" "$HERE/bin/$PLAT/$BIN"
[ "$IS_WIN" = 0 ] && chmod +x "$HERE/bin/$PLAT/$BIN"
echo "→ bin/$PLAT/$BIN ($(du -h "$HERE/bin/$PLAT/$BIN" | cut -f1))"

# 2026-12-03：同步进 DSH 插件包。0.3.6 发版时漏了这步，包里带的是旧二进制，
# 修好的 mcp 层（结构化错误 / scope hint / out_dir）根本没发出去。
PLUGIN_BIN="$REPO/packaging/dsh-plugin/bin/$PLAT"
if [ -d "$REPO/packaging/dsh-plugin" ]; then
  mkdir -p "$PLUGIN_BIN"
  cp "$HERE/bin/$PLAT/$BIN" "$PLUGIN_BIN/$BIN"
  [ "$IS_WIN" = 0 ] && chmod +x "$PLUGIN_BIN/$BIN"
  echo "→ 已同步 dsh-plugin/bin/$PLAT/$BIN"
fi

echo "下一步：npm pack && npm publish --access public"
