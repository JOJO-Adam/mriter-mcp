#!/usr/bin/env node
/**
 * @jojonadam/mriter-mcp — MCP server 启动器。
 *
 * 包内自带 <platform>-<arch>/mriter-mcp 单文件二进制（PyInstaller，含 _bundle 引擎），
 * 不需要本机 Python。Windows 下二进制带 .exe 后缀。找不到就如实报错，不给假备用路径
 * （PyPI 没有 mriter-mcp 包，pip/uvx 命令只会撞错）。
 */
import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const PLAT = `${process.platform}-${process.arch}`;
// win32 的 PyInstaller 产物是 mriter-mcp.exe；POSIX 是无后缀的 mriter-mcp。
const EXE_CANDIDATES = process.platform === "win32"
  ? [join(HERE, PLAT, "mriter-mcp.exe")]
  : [join(HERE, PLAT, "mriter-mcp")];
const EXE = EXE_CANDIDATES.find((p) => existsSync(p));

if (!EXE) {
  console.error(
    `[mriter-mcp] 本平台（${PLAT}）暂无预编译二进制。\n` +
    `本包只带 prebuilt 二进制；请从源码自建：见 https://github.com/JOJO-Adam/mriter-mcp`
  );
  process.exit(1);
}

const child = spawn(EXE, process.argv.slice(2), { stdio: "inherit" });
child.on("exit", (code, signal) => process.exit(signal ? 1 : (code ?? 1)));
child.on("error", (err) => {
  console.error(`[mriter-mcp] 启动失败：${err.message}`);
  process.exit(1);
});
