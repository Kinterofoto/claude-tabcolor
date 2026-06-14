# claude-tabcolor

Sync your **iTerm2 tab color** with a `/tabcolor` slash command in [Claude Code](https://claude.com/claude-code).

![demo](https://img.shields.io/badge/iTerm2-tab%20color-red)

## Install

```bash
npx claude-tabcolor
# or
pnpm dlx claude-tabcolor
```

That's it. It drops a `/tabcolor` command and a tiny script into your `~/.claude/` folder.

## Use

Inside Claude Code (running in iTerm2):

```
/tabcolor red
/tabcolor purple
/tabcolor #ff5733
/tabcolor off        # reset
```

Colors: `red green blue orange yellow purple pink cyan white gray off` — or any `#rrggbb` hex.

## How it works

iTerm2 has proprietary escape codes to set the tab color. Claude Code captures normal
command stdout, so those codes never reach the terminal. The script walks up the process
tree to find your real iTerm session tty and writes the escape codes straight to it.

Works only in **iTerm2** (the escape codes are iTerm-specific).

## Uninstall

```bash
rm ~/.claude/commands/tabcolor.md ~/.claude/scripts/iterm-tabcolor.sh
```

## License

MIT
