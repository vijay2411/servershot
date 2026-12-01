# servershot: usage

## 1. Before you install

| Check | Command | Expected |
|---|---|---|
| macOS | `uname` | `Darwin` |
| iTerm2 installed | `ls /Applications/iTerm.app` | no error |
| Homebrew (to install Hammerspoon) | `brew --version` | a version |
| Key-based SSH to each server, **no password prompt** | `ssh -o BatchMode=yes myserver true && echo ok` | `ok` |

If the last check fails, set up an SSH key for that server first (`ssh-copy-id myserver`, or add an `IdentityFile` to `~/.ssh/config`). servershot runs non-interactively, so it can't type passwords.

Nothing needs to be installed on the servers.

## 2. Install

```bash
git clone https://github.com/vijay2411/servershot.git ~/servershot
cd ~/servershot
./install.sh
```

The installer:
1. installs **Hammerspoon** with Homebrew, if it's missing (this is what listens for the hotkey)
2. links the `servershot` command into `/opt/homebrew/bin` (or `~/.local/bin`)
3. adds one line to `~/.hammerspoon/init.lua` that loads `servershot.lua`
4. starts Hammerspoon

Keep the cloned folder where it is. Hammerspoon loads the scripts from there.

## 3. Grant two permissions (one time)

macOS doesn't let a script grant these for you:

1. **Screen Recording**: System Settings → Privacy & Security → *Screen & System Audio Recording* → turn on **Hammerspoon**, then quit and reopen Hammerspoon from its menu-bar icon.
   If you press the hotkey before doing this, servershot shows a banner and opens that settings page for you.
2. **Automation**: on your first screenshot, macOS asks *"Hammerspoon wants to control iTerm"*. Click **Allow**.

Optional: Hammerspoon menu-bar icon → Preferences → **Launch Hammerspoon at login**.

## 4. Use it

1. In iTerm, open a tab that's connected to a server (`ssh myserver` or `mosh myserver`).
2. Press **Ctrl+Option+4** from any app. You get a crosshair: drag a box, press **Space** to capture a window, or press **Esc** to cancel.
3. A banner shows `📸 → myserver · path copied`.
4. Switch to that tab and press **⌘V**. You get `/home/you/.servershots/shot-20261119-154210.png`.

servershot uploads to whichever tab is **active in the front iTerm window**, even if you took the screenshot of another app.

| What's in the front iTerm tab | What happens |
|---|---|
| `ssh host` / `mosh host` | uploaded to that host, server path copied |
| a local shell | kept on your Mac, Mac path copied |
| ssh failed (offline, key missing) | kept on your Mac, banner shows the ssh error |

### From the command line

```bash
servershot                 # same as the hotkey
servershot diagram.png     # upload an existing image to the front tab's server
SERVERSHOT_TTY=ttys012 servershot diagram.png   # target a specific tab (tty) instead
```

The last line of output is machine-readable: `OK|host|remote-path`, `LOCAL|reason|local-path`, or `CANCEL`.

## 5. Configure

| What | Where | Default |
|---|---|---|
| Hotkey | `HOTKEY_MODS`, `HOTKEY_KEY` at the top of `servershot.lua` | Ctrl+Option+4 |
| Local folder | Asked during `install.sh`, saved to `~/.config/servershot/config` | `~/dev/ServerShots` |
| Remote folder (relative to the remote home) | `REMOTE_DIR` in `servershot` | `.servershots` |
| Days to keep (local and remote) | `KEEP_DAYS` in `servershot` | `7` |

After editing, reload Hammerspoon from its menu-bar icon (*Reload Config*).
To change the folder later, edit `SERVERSHOT_DIR` in `~/.config/servershot/config` or re-run `./install.sh`. Environment variables (`SERVERSHOT_DIR`, `SERVERSHOT_KEEP_DAYS`) override the config file, but only for CLI runs. Hammerspoon doesn't see your shell environment.

## 6. Troubleshooting

| Symptom | Fix |
|---|---|
| Pressing the hotkey does nothing | Is Hammerspoon running (hammer icon in the menu bar)? Open its Console and look for `Enabled hotkey ⌃⌥4`. If it's missing, check that `~/.hammerspoon/init.lua` has the `-- servershot` line. Another app may also own Ctrl+Option+4; change the hotkey. |
| Crosshair appears but the image is only wallpaper / empty | Screen Recording isn't granted to Hammerspoon. Grant it, then **quit and reopen** Hammerspoon. |
| "kept local (no iTerm window)" | iTerm isn't running, or the Automation permission was denied. Re-enable it: System Settings → Privacy & Security → Automation → Hammerspoon → iTerm. |
| "kept local (front iTerm tab isn't on a server)" | The active tab in the front iTerm window isn't running `ssh` or `mosh`. Click the server tab first. |
| "upload to X failed: Permission denied" | Key-based SSH isn't working for X. Run `ssh -o BatchMode=yes X true` to see why. |
| The first shot to a server is slow (~3 s) | Normal: it opens a connection. Later shots reuse it for 30 minutes (~0.7 s). |
| Wrong server when SSH'd through another server | Only the first hop is detected. Connect with `ssh -J jumphost target` (or `ProxyJump`) and the real target is used. |

## 7. Uninstall

```bash
cd ~/servershot && ./install.sh --uninstall
```

This removes the Hammerspoon hook and the CLI link. Hammerspoon itself, your screenshot folder, `~/.config/servershot/config` and files on your servers are left alone. To remove Hammerspoon: `brew uninstall --cask hammerspoon`.
