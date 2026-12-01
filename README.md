# 📸 servershot

**Screenshot → straight onto the server you're SSH'd into. One hotkey, zero sync.**

```text
⌃⌥4   ▸ drag a box
      ▸ 📸 → gpu-box · path copied
⌘V    ▸ you@gpu-box:~$ claude "fix this layout /home/you/.servershots/shot-20261119-154210.png"
```

![servershot demo: capture, upload, paste](docs/demo.gif)

**In the demo:**
1. Press **⌃⌥4** and drag a box
2. It uploads to the server in your open SSH tab in iTerm
3. Press **⌘V** to paste the server path

▶️ [Watch the full video with sound-free 1512 px quality](docs/demo.mp4)

## ✨ What this is
- ⌨️ **Its own hotkey** (⌃⌥4), separate from ⌘⇧3/⌘⇧4
- 🎯 **Sends to the current server only**: whatever the front iTerm tab is ssh/mosh'd into
- 📋 **Copies the server-side path**, so ⌘V just works for Claude Code, vim, `cat` and anything else on the server
- ⚡ **~0.7 s** per shot (one reused SSH connection per host)
- 🔒 **Private by default**: owner-only files, deleted after 7 days on both ends
- 🪶 **Nothing to install on servers**

## ❌ What this isn't
- 🚫 Not a sync tool: your normal screenshots never leave your Mac
- 🚫 Doesn't send to every server, only the one in front of you
- 🚫 Doesn't follow nested hops (`ssh A` then `ssh B` uploads to A; use `ssh -J A B`)
- 🚫 Doesn't support Finder drag-and-drop; you paste the path
- 🚫 iTerm2 on macOS only (for now)

## 💪 Why this exists
Paste a screenshot into a remote terminal and you get `/Users/me/Desktop/Screenshot…png`, a path the server has never heard of. So you `scp`, retype the path and lose your flow, all to show an agent one image.

| Alternative | Why it falls short |
|---|---|
| Manual `scp` | Seven steps for one picture |
| Sync your Screenshots folder | Ships every private screenshot to every box |
| iTerm Option-drag upload | Needs shell integration on every server, and gives no usable path |
| sshfs / reverse mounts | Die when the laptop sleeps |

I wanted *screenshot here, path there*. So I built it.

## 👥 Who this is for
✅ **Use this if you:**
- 🤖 run Claude Code, Codex or other agents on remote VMs
- 🖥️ live in iTerm2 over ssh or mosh
- 🔑 use key-based SSH

❌ **Don't use this if you:**
- 🔐 log in with passwords
- 🪟 aren't on macOS
- 🧭 chain through several servers by hand

## 🔧 Tech stack
| Layer | Tech |
|---|---|
| Capture | macOS `screencapture -i` |
| Hotkey | Hammerspoon |
| Target detection | iTerm2 AppleScript + `ps` |
| Transfer | `ssh` with ControlMaster |
| Code | ~100 lines of zsh + 40 of Lua |

## ⚠️ Requirements
| Requirement | Why | How to verify |
|---|---|---|
| macOS + iTerm2 | Reads the front tab via AppleScript | `ls /Applications/iTerm.app` |
| Key-based SSH | Uploads run non-interactively | `ssh -o BatchMode=yes HOST true` |
| Screen Recording for Hammerspoon | Lets it capture | Privacy & Security → Screen Recording |
| Automation: Hammerspoon → iTerm | Reads the front tab's tty | Click **Allow** on the first shot |

## 🧠 How it works under the hood
```text
 ⌃⌥4 ──▶ screencapture -i ──▶ ~/dev/ServerShots/shot-*.png
                                     │
 front iTerm tab ──▶ tty ──▶ ps ──▶ ssh / mosh-client ──▶ host
                                     │
              ssh (shared connection) ──▶ host:~/.servershots/
                                     │
                     server path ──▶ clipboard ──▶ ⌘V
```
Hammerspoon catches the hotkey and runs `servershot`. It captures a region, asks iTerm which tty the front tab uses, finds the `ssh` or `mosh-client` process on it, pipes the image to that host and copies the absolute remote path.

- 🔍 **Reads the live process**, so there's no host list to maintain
- 🔁 **Private ControlPath**, so it reuses connections without touching `~/.ssh/config`
- 📦 **`cat >` over ssh, not scp**, so your port, user, key and jump-host flags carry over unchanged
- 🛟 **Falls back safely**: if there's no server, the shot stays local and the Mac path is copied

## 📖 More
- 📘 **[USAGE.md](USAGE.md)**: install, permissions, CLI, configuration, troubleshooting, uninstall
- 📄 [LICENSE](LICENSE): MIT

Quick start: `git clone https://github.com/vijay2411/servershot && cd servershot && ./install.sh`

## 🚧 Status
Used daily with iTerm2 over ssh and mosh. Next: Terminal.app and Ghostty. Issues and PRs welcome.
