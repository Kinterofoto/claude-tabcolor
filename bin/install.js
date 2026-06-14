#!/usr/bin/env node
"use strict";

const fs = require("fs");
const os = require("os");
const path = require("path");

const HOME = os.homedir();
const CLAUDE_DIR = path.join(HOME, ".claude");
const COMMANDS_DIR = path.join(CLAUDE_DIR, "commands");
const SCRIPTS_DIR = path.join(CLAUDE_DIR, "scripts");

const SCRIPT_SRC = path.join(__dirname, "..", "assets", "iterm-tabcolor.sh");
const SCRIPT_DEST = path.join(SCRIPTS_DIR, "iterm-tabcolor.sh");
const COMMAND_DEST = path.join(COMMANDS_DIR, "tabcolor.md");

const green = (s) => `\x1b[32m${s}\x1b[0m`;
const dim = (s) => `\x1b[2m${s}\x1b[0m`;
const red = (s) => `\x1b[31m${s}\x1b[0m`;

function commandFile(scriptPath) {
  return `---
description: Set the iTerm2 tab color (red, green, blue, #hex, off...)
argument-hint: <color|#rrggbb|off>
allowed-tools: Bash(${scriptPath}:*)
---

Run the iTerm tab-color script with the user's argument and report the result concisely.

\`\`\`
!\`${scriptPath} "$ARGUMENTS"\`
\`\`\`

Available colors: red, green, blue, orange, yellow, purple, pink, cyan, white, gray, off (reset). Hex like \`#ff5733\` also works.
`;
}

try {
  fs.mkdirSync(COMMANDS_DIR, { recursive: true });
  fs.mkdirSync(SCRIPTS_DIR, { recursive: true });

  fs.copyFileSync(SCRIPT_SRC, SCRIPT_DEST);
  fs.chmodSync(SCRIPT_DEST, 0o755);

  fs.writeFileSync(COMMAND_DEST, commandFile(SCRIPT_DEST), "utf8");

  console.log(green("✔") + " Installed " + green("/tabcolor") + " command to ~/.claude");
  console.log(dim("  command: " + COMMAND_DEST));
  console.log(dim("  script:  " + SCRIPT_DEST));
  console.log("");
  console.log("  Open Claude Code in iTerm2 and try: " + green("/tabcolor red"));
  console.log(dim("  Colors: red green blue orange yellow purple pink cyan white gray off (or #rrggbb)"));
} catch (err) {
  console.error(red("✖ Install failed: ") + err.message);
  process.exit(1);
}
