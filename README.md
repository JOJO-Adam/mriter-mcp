# @jojonadam/mriter-mcp

**Mriter（我的制作人）的 MCP server** —— 本地编曲引擎，把「歌词 / 风格 / 参数」编成多轨曲，直出 `.mid` 与 `.gp8`（Guitar Pro 8）。
词与音频**不出设备**，无上传、无账号、无联网调用。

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
