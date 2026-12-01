#!/bin/zsh
# servershot installer — idempotent, safe to re-run.
#   ./install.sh            install
#   ./install.sh --uninstall
set -euo pipefail

HERE="${0:A:h}"
HS_DIR="$HOME/.hammerspoon"
HS_INIT="$HS_DIR/init.lua"
LOAD_LINE="dofile(\"$HERE/servershot.lua\") -- servershot"
BIN_DIR="$HOME/.local/bin"
[[ -d /opt/homebrew/bin && -w /opt/homebrew/bin ]] && BIN_DIR=/opt/homebrew/bin
WARM_LABEL="local.servershot.warm"
WARM_PLIST="$HOME/Library/LaunchAgents/$WARM_LABEL.plist"

say()  { print -P "%F{cyan}==>%f $*"; }
warn() { print -P "%F{yellow}!!%f  $*"; }
die()  { print -P "%F{red}xx%f  $*"; exit 1; }

if [[ ${1:-} == --uninstall ]]; then
  say "Removing servershot"
  [[ -f $HS_INIT ]] && sed -i '' '/-- servershot$/d' "$HS_INIT"
  for d in /opt/homebrew/bin "$HOME/.local/bin"; do
    [[ -L $d/servershot ]] && rm -f "$d/servershot"
  done
  launchctl bootout "gui/$(id -u)/$WARM_LABEL" 2>/dev/null || true
  rm -f "$WARM_PLIST"
  pgrep -q Hammerspoon && open -g "hammerspoon://reload" 2>/dev/null || true
  say "Done. Hammerspoon, your screenshot folder and ~/.config/servershot were left in place."
  exit 0
fi

[[ $(uname) == Darwin ]] || die "servershot is macOS-only."
[[ -d /Applications/iTerm.app ]] || die "iTerm2 not found in /Applications (servershot only supports iTerm2)."

if [[ ! -d /Applications/Hammerspoon.app ]]; then
  command -v brew >/dev/null || die "Homebrew not found. Install it from https://brew.sh or install Hammerspoon manually from https://www.hammerspoon.org"
  say "Installing Hammerspoon (hotkey runner)"
  brew install --cask hammerspoon
fi

chmod +x "$HERE/servershot" "$HERE/servershot-warm"

# ---- where to keep screenshots locally (saved to a config file) ------------
CONFIG_DIR="$HOME/.config/servershot"
CONFIG="$CONFIG_DIR/config"
DEFAULT_SHOT_DIR="$HOME/dev/ServerShots"
shot_dir="$DEFAULT_SHOT_DIR"
if [[ -t 0 ]]; then
  read -r "?Local screenshot folder [$DEFAULT_SHOT_DIR]: " answer
  [[ -n ${answer:-} ]] && shot_dir="${answer/#\~/$HOME}"
fi
mkdir -p "$shot_dir" && chmod 700 "$shot_dir"
mkdir -p "$CONFIG_DIR"
print -r -- "SERVERSHOT_DIR=\"$shot_dir\"" > "$CONFIG"
say "Screenshots will be kept in $shot_dir (config: $CONFIG)"

say "Linking servershot into $BIN_DIR"
mkdir -p "$BIN_DIR"
ln -sf "$HERE/servershot" "$BIN_DIR/servershot"
[[ :$PATH: == *:$BIN_DIR:* ]] || warn "$BIN_DIR is not on your PATH (only needed for the CLI; the hotkey works anyway)."

say "Keeping SSH connections warm in the background (every 10 min)"
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cat > "$WARM_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$WARM_LABEL</string>
  <key>ProgramArguments</key>
  <array><string>$HERE/servershot-warm</string></array>
  <key>StartInterval</key><integer>600</integer>
  <key>RunAtLoad</key><true/>
  <key>StandardOutPath</key><string>$HOME/Library/Logs/servershot-warm.log</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/servershot-warm.log</string>
</dict>
</plist>
PLIST
launchctl bootout "gui/$(id -u)/$WARM_LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$WARM_PLIST"

say "Hooking into $HS_INIT"
mkdir -p "$HS_DIR"
touch "$HS_INIT"
sed -i '' '/-- servershot$/d' "$HS_INIT"
print -r -- "$LOAD_LINE" >> "$HS_INIT"

say "Starting Hammerspoon"
if pgrep -q Hammerspoon; then
  osascript -e 'quit app "Hammerspoon"'; sleep 2
fi
open -a Hammerspoon

cat <<'EOF'

  ✅ Installed. Two one-time permissions are left (macOS won't let a script grant them):

  1. Screen Recording  → System Settings ▸ Privacy & Security ▸ Screen & System Audio Recording
                          turn ON "Hammerspoon", then quit & reopen Hammerspoon.
  2. Automation        → on your first shot macOS asks "Hammerspoon wants to control iTerm".
                          Click Allow.

  Optional: Hammerspoon menu-bar icon ▸ Preferences ▸ "Launch Hammerspoon at login".

  Try it: in an iTerm tab that's ssh/mosh'd into a server, press  Ctrl+Option+4,
  drag a box, then ⌘V in that tab.
EOF
