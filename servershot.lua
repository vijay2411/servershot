-- servershot hotkey for Hammerspoon.
-- Ctrl+Option+4 → region capture → upload to the server in the front iTerm tab
-- → server path on the clipboard (just Cmd+V in the terminal).
--
-- Load from ~/.hammerspoon/init.lua:
--   dofile("/path/to/servershot/servershot.lua")
local here = debug.getinfo(1, "S").source:match("^@(.*/)") or "./"
local SCRIPT = here .. "servershot"
local HOTKEY_MODS, HOTKEY_KEY = { "ctrl", "alt" }, "4"

local running = false

local function run()
  if running then return end
  if not hs.screenRecordingState() then
    hs.screenRecordingState(true) -- triggers the macOS prompt
    hs.alert.show("📸 servershot needs Screen Recording for Hammerspoon.\n"
      .. "Enable it, then quit & reopen Hammerspoon.", 6)
    hs.urlevent.openURL(
      "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")
    return
  end
  running = true
  hs.task.new(SCRIPT, function(code, stdout, stderr)
    running = false
    local last = (stdout or ""):match("([^\n]*)\n?$") or ""
    local kind, a = last:match("^(%u+)|([^|]*)|")
    if last == "CANCEL" then return end
    if kind == "OK" then
      hs.alert.show("📸 → " .. a .. "  ·  path copied, ⌘V in the terminal", 2.5)
    elseif kind == "LOCAL" then
      hs.alert.show("📸 kept local (" .. a .. ")  ·  Mac path copied", 3.5)
    else
      hs.alert.show("📸 servershot failed (exit " .. tostring(code) .. "): "
        .. ((stderr ~= nil and stderr ~= "") and stderr or last), 5)
    end
  end):start()
end

hs.hotkey.bind(HOTKEY_MODS, HOTKEY_KEY, run)
