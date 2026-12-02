# @jojonadam/mriter-mcp

**Mriter** — a local arrangement engine exposed as an MCP server. Give it lyrics, a style and a few parameters; it composes a multi-track arrangement and writes `.mid` and `.gp8` (Guitar Pro 8) files.
Lyrics and audio **never leave your machine**: no upload, no account, no network calls.

> Ships a single-file binary with the engine and corpus baked in — **no local Python needed**. Prebuilt for `darwin-arm64` (Apple Silicon).
> The engine and corpus live in a private repo; this repo is the packaging layer only.

[中文说明 ↓](#中文)

## Install

```bash
npm i -g @jojonadam/mriter-mcp     # or just use npx, no global install
```

## Wire it into an MCP host (Claude Desktop / WorkBuddy / others)

```json
{
  "mcpServers": {
    "mriter": {
      "command": "npx",
      "args": ["-y", "@jojonadam/mriter-mcp"]
    }
  }
}
```

## Tools

| Tool | What it does |
|---|---|
| `mriter_compose` | Full arrangement: lyrics / style / params → multi-track song, writes `.mid` + `.gp8`, returns section coordinates, lineup, reproducible seed, symbol fingerprints, and hand-off prompts for Suno / Qishui. Supports `scope` partial re-roll (regenerate one track of one section); same seed + same params = identical output |
| `mriter_styles` | 33 arrangement styles across 6 families + the default. Its `id` is the only legal value for the `style` argument elsewhere |
| `mriter_sources` | Sound-source panel for a style: acoustic/synth options per seat, defaults, switching cost (timbre only — never touches notes) |
| `mriter_random` | Draw a reproducible parameter set for a style |
| `mriter_suggest` | Suggest style and direction from a line of lyrics or a short text |
| `mriter_diagnose` | Lyrics health check: rhyme, clichés, line-length spread, particle/adverb density (suggestions only, never rewrites) |

## Tiers (gates are enforced inside the engine)

| Tier | Tracks | Export |
|---|---|---|
| `free` | 4 | MIDI only |
| `base` | 6 | MIDI + GP8 |
| `pro` | unlimited (10-track layering for electro styles) | MIDI + GP8 |

Over-tier selections are clamped rather than rejected, and reported in `lineup.tier_cap`.

## Notes

- `bars` only applies to **instrumental** (club-form) arrangements: **minimum 64 bars** (8 blocks × 8), snapped to multiples of 8.
  When clamped, the response carries `bars_requested` + `bars_note` — it never silently shrinks. With lyrics, form comes from the lyrics and `bars` is ignored.
- Output dir: `out_dir` argument, or env `MRITER_OUT`; default `./mriter-out`.
- Engine unpack cache: `~/.cache/mriter-mcp/` (override with `MRITER_CACHE`).

## Repo layout

```
bin/mriter-mcp.js       launcher — picks the prebuilt binary for this platform and execs it
bin/<plat>/mriter-mcp   prebuilt binary (not in git; produced by build.sh)
build.sh                build the binary from the engine repo (PyInstaller onefile, injects _bundle)
package.json            npm metadata and bin mapping
```

Build it yourself:

```bash
./build.sh                 # defaults to the engine repo at ~/AI_Projects/Mriter
MRITER_HOME=/path ./build.sh
```

Requires the engine repo's `packaging/mcp-server` plus a venv with PyInstaller:
`python3 -m venv /tmp/mbuild && /tmp/mbuild/bin/pip install pyinstaller`.

## Other install paths

- Python: `pip install mriter-mcp` → `mriter-mcp`
- uvx: `uvx --from mriter-mcp mriter-mcp`
- Other platforms: this package only bundles `darwin-arm64`; use one of the two paths above

## License

UNLICENSED (proprietary engine). The binary is distributed via npm for normal npm-style use; no source license is granted.

---

# 中文

**Mriter（我的制作人）的 MCP server** —— 本地编曲引擎，把「歌词 / 风格 / 参数」编成多轨曲，直出 `.mid` 与 `.gp8`（Guitar Pro 8）。
词与音频**不出设备**：无上传、无账号、无联网调用。

> 自带单文件二进制（含引擎与语料），**不需要本机 Python**。当前预编译平台：`darwin-arm64`。
> 引擎与语料在私有仓，本仓只放打包层。

## 装

```bash
npm i -g @jojonadam/mriter-mcp     # 或用 npx，无需全局安装
```

## 接到 MCP 宿主（Claude Desktop / WorkBuddy / 其它）

```json
{
  "mcpServers": {
    "mriter": {
      "command": "npx",
      "args": ["-y", "@jojonadam/mriter-mcp"]
    }
  }
}
```

## 工具

| 工具 | 做什么 |
|---|---|
| `mriter_compose` | 完整编曲：歌词/风格/参数 → 多轨曲，写 `.mid` + `.gp8`，返回段落坐标、编制、可复现 seed、符号指纹、给 Suno/汽水 的落地提示词。支持 `scope` 局部重 Roll（只重生成一段的一轨）；同 seed 同参数必出同一产物 |
| `mriter_styles` | 33 种编曲风格（6 大家族）+ 默认风格。`id` 是其它工具 `style` 的唯一合法取值 |
| `mriter_sources` | 某风格的声源面板：每席位原声/合成器选项、默认声源、切换代价（只改音色不改音符） |
| `mriter_random` | 按风格随机给一组可复现参数（抽签） |
| `mriter_suggest` | 从一句词/一段文本推风格与方向建议 |
| `mriter_diagnose` | 歌词体检：韵脚、套话、句长落差、助词/副词密度（只建议不改词） |

## 计费与档位（引擎内置闸门）

| 档 | 轨数 | 可导出 |
|---|---|---|
| `free` | 4 轨 | 仅 MIDI |
| `base` | 6 轨 | MIDI + GP8 |
| `pro` | 不限（电子风格 10 轨分层） | MIDI + GP8 |

超档不报错、只钳制，并在返回的 `lineup.tier_cap` 里说明。

## 注意

- `bars` 只在**无词**（club 曲式）时生效：**最小 64 小节**（8 段×8），按 8 的倍数吸附；
  被吸附时返回 `bars_requested` + `bars_note`，不会静默改小。有词时曲式由歌词决定，`bars` 不参与。
- 输出目录：参数 `out_dir`，或环境变量 `MRITER_OUT`，默认 `./mriter-out`。
- 引擎解包缓存：`~/.cache/mriter-mcp/`（`MRITER_CACHE` 可改）。

## 本仓结构

```
bin/mriter-mcp.js       启动器（挑本平台预编译二进制并 exec，缺平台时给出来路）
bin/<plat>/mriter-mcp   预编译二进制（不进 git，由 build.sh 现打）
build.sh                从引擎仓构建（PyInstaller onefile，注入 _bundle）
package.json            npm 元数据与 bin 映射
```

自己构建：

```bash
./build.sh                 # 默认引擎仓 ~/AI_Projects/Mriter
MRITER_HOME=/path ./build.sh
```

需要引擎仓的 `packaging/mcp-server` + 一个装了 PyInstaller 的 venv：
`python3 -m venv /tmp/mbuild && /tmp/mbuild/bin/pip install pyinstaller`。

## 其它安装方式

- Python 版：`pip install mriter-mcp` → `mriter-mcp`
- uvx 版：`uvx --from mriter-mcp mriter-mcp`
- 其它平台：本包只带 `darwin-arm64` 二进制，其它平台走上面两条

## 许可

UNLICENSED（引擎私有）。二进制随 npm 分发，允许按 npm 常规方式使用；不含源码授权。
