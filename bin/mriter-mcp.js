#!/usr/bin/env node
/**
 * @jojonadam/mriter-mcp — MCP server 启动器。
 *
 * 包内自带 <platform>-<arch>/mriter-mcp 单文件二进制（PyInstaller，含 _bundle 引擎），
 * 不需要本机 Python。找不到本平台二进制时给出去路（pip/uvx 版），不要假装能跑。
 */
import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const PLAT = `${process.platform}-${process.arch}`;
const EXE = join(HERE, PLAT, "mriter-mcp");

if (!existsSync(EXE)) {
  console.error(
    `[mriter-mcp] 本平台（${PLAT}）暂无预编译二进制。\n` +
    `可选：\n` +
    `  · Python 版：pip install mriter-mcp && mriter-mcp\n` +
    `  · uvx 版：  uvx --from mriter-mcp mriter-mcp\n` +
    `  · 自建：   见 https://github.com/JOJO-Adam/mriter-mcp`
  );
  process.exit(1);
}

const child = spawn(EXE, process.argv.slice(2), { stdio: "inherit" });
child.on("exit", (code, signal) => process.exit(signal ? 1 : (code ?? 1)));
child.on("error", (err) => {
  console.error(`[mriter-mcp] 启动失败：${err.message}`);
  process.exit(1);
});
