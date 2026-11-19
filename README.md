# 📸 servershot

Press **Ctrl+Option+4**, drag a box, then **⌘V** in your SSH/mosh tab → `/home/you/.servershots/shot-20261119-154210.png` — a path that actually exists *on the server*.

## ✨ What this is
- ⌨️ A dedicated screenshot hotkey, separate from ⌘⇧3/⌘⇧4
- 🎯 Uploads only to the server the **front iTerm tab** is connected to (ssh or mosh)
- 📋 Puts the **server-side** path on your clipboard
- ⚡ Reuses one SSH connection per host (~0.7 s after the first shot)
- 🧹 Deletes shots older than 7 days, locally and on the server
- 🪶 Nothing to install on servers

## ❌ What this isn't
- 🚫 Doesn't sync your normal screenshots — only ones taken with this hotkey
- 🚫 Doesn't broadcast to every server
- 🚫 Doesn't follow nested hops (laptop → A → B uploads to A)
- 🚫 Doesn't make Finder drag-and-drop work — paste the path instead
- 🚫 iTerm only (no Terminal.app / Ghostty yet)

## 💪 Why this exists
Pasting or dragging a screenshot into a remote terminal (e.g. Claude Code on a VM) gives a Mac path the server can't open.

| Alternative | Limitation |
|---|---|
| Manual `scp` | Too slow and fiddly for every screenshot |
| Sync the Screenshots folder | Leaks every private screenshot to every server |
| iTerm Option-drag upload | Needs shell integration on every server; no usable path |
| sshfs / reverse mount | Breaks whenever the laptop sleeps |

I wanted one hotkey that lands the image on *this* server. So I built it.

## 👥 Who this is for
✅ **Use this if you:** 🖥️ work in iTerm over ssh/mosh · 🤖 feed screenshots to agents on remote boxes · 🔐 have key-based SSH

❌ **Don't use this if you:** 🔑 log in with passwords · 🪟 aren't on macOS · 🧭 hop through several servers

## 🔧 Tech stack
| Layer | Tech |
|---|---|
| Capture | macOS `screencapture -i` |
| Hotkey | Hammerspoon |
| Target detection | iTerm AppleScript (tab tty) + `ps` |
| Transfer | `ssh` with ControlMaster/ControlPersist |

## ⚠️ Requirements
| Requirement | Why | How to verify |
|---|---|---|
| macOS + iTerm2 | Reads the front tab via iTerm's AppleScript | `ls /Applications/iTerm.app` |
| Key-based SSH to the host | Upload runs with `BatchMode=yes` | `ssh -o BatchMode=yes HOST true` |
| Screen Recording for Hammerspoon | Lets it capture | System Settings → Privacy → Screen Recording |
| Automation: Hammerspoon → iTerm | Reads front tab's tty | Allow on first prompt |

## 🧠 How it works under the hood
```
Ctrl+Opt+4 ─▶ screencapture -i ─▶ ~/ServerShots/shot-*.png
                                        │
iTerm front tab ─▶ tty ─▶ ps: ssh/mosh-client ─▶ destination host
                                        │
            ssh (shared master conn) ─▶ ~/.servershots/ on host
                                        │
                     remote path ─▶ clipboard ─▶ ⌘V
```
Hammerspoon runs the `servershot` script. It captures a region, asks iTerm which tty the front tab uses, finds the foreground `ssh` or `mosh-client` process on it, pipes the file over ssh into `~/.servershots/`, and copies the absolute remote path.

- 🔍 Reads the target from the live process, so there's no host list to maintain
- 🔁 Private ControlPath (`~/.ssh/servershot-%C`), so your `~/.ssh/config` is untouched
- 📦 Uses `cat >` over ssh (not scp), so ssh port/user/key options carry over unchanged
- 🛟 Falls back to keeping the file local and copying the Mac path

**Things you can configure** (top of `servershot` / `servershot.lua`):
```sh
LOCAL_DIR=~/ServerShots   REMOTE_DIR=.servershots   KEEP_DAYS=7
HOTKEY_MODS={"ctrl","alt"}  HOTKEY_KEY="4"
```

## 📖 More
- 📘 [USAGE.md](USAGE.md): install, permissions, CLI, configuration, troubleshooting, uninstall
- 📄 [LICENSE](LICENSE): MIT

## 🚧 Status
Works day-to-day with iTerm2 over ssh and mosh. Next: Terminal.app / Ghostty support. Issues and PRs welcome.
