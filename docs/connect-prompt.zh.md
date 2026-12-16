# 官网用：中文接入提示词（复制给你的 Agent）

> 用途：中文用户不读英文 README，直接在官网复制这段发给自己的 Agent，让 Agent 自己配好 MCP。
> 放在 `mriter.com` 的「接入」区块，或 README 的中文入口页。

---

请帮我把 **Mriter（我的制作人）** 的 MCP server 接进来。

**1. 写入 MCP 配置**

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

配置位置按你所在的宿主来定：Claude Desktop 是 `claude_desktop_config.json`；WorkBuddy 在「连接器 / MCP」里加自定义 server；其它宿主按各自文档。写好后需要重启宿主。

**2. 确认连通**

重启后你应该能看到 6 个工具：
`mriter_compose`、`mriter_styles`、`mriter_sources`、`mriter_random`、`mriter_suggest`、`mriter_diagnose`。

先用 `mriter_styles` 列一次风格清单（应有 33 个），再用 `mriter_compose` 生成一条 64 小节的样例。

**3. 告诉我产物在哪**

生成会写出 `.mid` 与 `.gp8`（Guitar Pro 8）文件，默认在 `./mriter-out`，把实际路径列给我。

**4. 边界**

- 词与音频**不出本机**。首次用 `mriter-mcp login` 登录一次（设备码，90 天有效），之后编曲全程本地、不联网。
- 自带 `darwin-arm64`（Apple Silicon）和 `win32-x64`（64 位 Windows）两个预编译二进制，启动器自动选，无需 Python、无需安装步骤。其它平台可从源码自建；PyPI 没有 `mriter-mcp` 包，`pip`/`uvx` 命令无效。
- `bars` 只在无歌词时生效，最小 64 小节、按 8 的倍数吸附。

---

## 备用短版（放在按钮旁的一行提示）

> 把这段话发给你自己的 Agent，它会帮你接好 Mriter：
> 「请把 `@jojonadam/mriter-mcp` 加进你的 MCP 配置（command=npx，args=-y @jojonadam/mriter-mcp），重启后确认能看到 6 个 mriter_* 工具，并用 mriter_styles 列出 33 个风格验证连通。」
