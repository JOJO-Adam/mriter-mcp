# @jojonadam/mriter-mcp

**Mriter** — a local arrangement engine exposed as an MCP server. Give it lyrics, a style and a few parameters; it composes a multi-track arrangement and writes `.mid` and `.gp8` (Guitar Pro 8) files.
Lyrics and audio **never leave your machine**: no upload. A one-time sign-in (`mriter-mcp login`, device code, valid 90 days) is required; after that, composing runs fully offline.

> Ships a single-file binary with the engine and corpus baked in — **no local Python needed**. Prebuilt for `darwin-arm64` (Apple Silicon) and `win32-x64` (64-bit Windows).
> The engine and corpus live in a private repo; this repo is the packaging layer only.

## Install

```bash
npm i -g @jojonadam/mriter-mcp     # or just use npx, no global install
```

## Wire it into an MCP host (Claude Desktop / Cursor / WorkBuddy / others)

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
| `mriter_compose` | Full arrangement: lyrics / style / params → multi-track song, writes `.mid` + `.gp8`, returns section coordinates, lineup, reproducible seed, symbol fingerprints, and hand-off prompts for Suno-style vocal platforms. Supports `scope` partial re-roll for **band arrangements** (electronic styles: only `vocal`; drums/bass/rhythm/lead are synth-layered and rejected with `error.code=scope_unsupported_for_style`); same seed + same params = identical output |
| `mriter_styles` | 33 arrangement styles across 6 families + the default. Its `id` is the only legal value for the `style` argument elsewhere |
| `mriter_sources` | Sound-source panel for a style: acoustic/synth options per seat, defaults, switching cost (timbre only — never touches notes) |
| `mriter_random` | Draw a reproducible parameter set for a style |
| `mriter_suggest` | Suggest style and direction from a line of lyrics or a short text |
| `mriter_diagnose` | Lyrics health check: rhyme, clichés, line-length spread, particle/adverb density (suggestions only, never rewrites) |

## Beta: everything is open

We are not charging yet — the bar is 1,000+ registered users, and until then it stays free.
**Omit `tier` and you get the top tier**: no track cap, all export formats (MIDI + GP8).

The tier mechanism still exists inside the engine (`free` = 4 tracks + MIDI only, `base` = 6 + GP8,
`pro` = unlimited), kept for self-checks and for reproducing older behaviour; pass it explicitly if you
need it. Over-tier selections are clamped rather than rejected and reported in `lineup.tier_cap`.
The remaining ceilings are arrangement limits, not a price list: 6 tracks for most styles,
up to 10 for electro styles (layered).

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

## Platform support

This package bundles prebuilt binaries for `darwin-arm64` (Apple Silicon) and `win32-x64` (64-bit Windows). The launcher picks the right one automatically — no Python, no install steps.

There is no PyPI package named `mriter-mcp`; `pip install mriter-mcp` / `uvx --from mriter-mcp` do not work. For other platforms, build from source: https://github.com/JOJO-Adam/mriter-mcp

## 中文用户 / Chinese users

This README is English-first. Onboarding in Chinese is done on the website: copy the connect prompt at
[mriter.com](https://mriter.com) and paste it to your own agent — it will write the MCP config for you.

## License

UNLICENSED (proprietary engine). The binary is distributed via npm for normal npm-style use; no source license is granted.
