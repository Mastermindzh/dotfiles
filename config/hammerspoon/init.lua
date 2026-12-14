hs.autoLaunch(true)
-- lets scripts talk to Hammerspoon: /Applications/Hammerspoon.app/Contents/Frameworks/hs/hs -c '<lua>'
require("hs.ipc")

local types = hs.eventtap.event.types
local props = hs.eventtap.event.properties

-- Physical keyboards get ctrl/cmd swapped by hidutil (config/aerospace/swap-ctrl-cmd.sh), which only applies to
-- keyboards connected at the time. Rerun it when a usb device is plugged in or the mac wakes up.
local swapScript = os.getenv("HOME") .. "/.config/aerospace/swap-ctrl-cmd.sh"
local function swapKeyboards()
  hs.task.new("/bin/bash", nil, { swapScript }):start()
end
-- globals so they aren't garbage collected
keyboardWatcher = hs.usb.watcher.new(function(device)
  if device.eventType == "added" then
    hs.timer.doAfter(1, swapKeyboards)
  end
end):start()
wakeWatcher = hs.caffeinate.watcher.new(function(event)
  if event == hs.caffeinate.watcher.systemDidWake then
    swapKeyboards()
  end
end):start()

-- Remote desktops (NoMachine, RustDesk) post their key events directly instead of through a keyboard, so hidutil
-- doesn't apply to them. Swap ctrl and cmd for events from those processes (turn off their own ctrl/cmd swap).
local remoteApps = { "/NoMachine.app/", "/RustDesk.app/" }
local remotePids = {}

local function isRemote(pid)
  if not pid or pid <= 0 then
    return false
  end
  if remotePids[pid] == nil then
    local path = hs.execute("/bin/ps -o comm= -p " .. pid) or ""
    remotePids[pid] = false
    for _, app in ipairs(remoteApps) do
      if path:find(app, 1, true) then
        remotePids[pid] = true
      end
    end
  end
  return remotePids[pid]
end

-- modifier key codes in flagsChanged events: left/right ctrl <-> left/right cmd
local swapKeys = { [59] = 55, [62] = 54, [55] = 59, [54] = 62 }

local function swapCtrlCmd(event)
  local flags = event:getFlags()
  flags.ctrl, flags.cmd = flags.cmd, flags.ctrl
  event:setFlags(flags)
  local key = swapKeys[event:getKeyCode()]
  if key and event:getType() == types.flagsChanged then
    event:setKeyCode(key)
  end
end

-- Linux style word navigation: ctrl(+shift)+arrows/backspace/delete jump, select or delete by word.
-- The physical ctrl arrives as cmd, macOS wants alt for words. kitty does this itself (config/kitty/macos.conf).
local wordKeys = {}
for _, name in ipairs({ "left", "right", "delete", "forwarddelete" }) do
  wordKeys[hs.keycodes.map[name]] = true
end

local skipApps = { ["net.kovidgoyal.kitty"] = true }

local function wordNavigation(event)
  local flags = event:getFlags()
  if not flags.cmd or flags.alt or flags.ctrl then
    return
  end
  local app = hs.application.frontmostApplication()
  if app and skipApps[app:bundleID()] then
    return
  end
  flags.cmd = nil
  flags.alt = true
  event:setFlags(flags)
end

-- i3: Print / $mod+Print / $mod+shift+Print (flameshot). Print screen is f13 on pc keyboards and keycode 255
-- over NoMachine, aerospace can't bind either reliably so the screenshots are handled here.
-- full screen to ~/Pictures/Screenshots / Shottr area capture with its editor / Shottr delayed capture
local printKeys = { [hs.keycodes.map.f13] = true, [255] = true }

local function screenshot(mods)
  if mods.ctrl and mods.shift then
    hs.urlevent.openURL("shottr://grab/delayed?then=edit")
  elseif mods.ctrl then
    hs.urlevent.openURL("shottr://grab/area?then=edit")
  else
    local file = os.getenv("HOME") .. "/Pictures/Screenshots/Screenshot " .. os.date("%Y-%m-%d_%H-%M-%S") .. ".png"
    hs.task.new("/usr/sbin/screencapture", nil, { "-x", "-m", file }):start()
  end
end

-- one handler so the remote swap always runs before the others, returns true to swallow the event
function handleKey(event)
  if isRemote(event:getProperty(props.eventSourceUnixProcessID)) then
    swapCtrlCmd(event)
  end
  if event:getType() ~= types.keyDown then
    return false
  end

  local key = event:getKeyCode()
  if printKeys[key] then
    screenshot(event:getFlags())
    return true
  end
  if wordKeys[key] then
    wordNavigation(event)
  end
  return false
end

-- global so it isn't garbage collected
keyboardTap = hs.eventtap.new({ types.keyDown, types.keyUp, types.flagsChanged }, handleKey):start()

-- i3: $mod+colon (rofi emoji) opens the macOS emoji picker (ctrl+cmd+space in every app's Edit menu)
-- global so it isn't garbage collected
emojiPicker = hs.hotkey.bind({ "ctrl", "shift" }, ";", function()
  hs.eventtap.keyStroke({ "ctrl", "cmd" }, "space", 0)
end)

-- SketchyBar is topmost (to cover the menu bar), hide it while an app covers the whole screen
-- (presentations, native fullscreen). Only shows a bar it hid itself, the menu bar hover hides it too.
local sketchybar = "/opt/homebrew/bin/sketchybar"
local barHidden = false

-- system overlays that span the whole screen (notification banners draw in a full screen window)
local notFullscreen = { ["Window Server"] = true, ["Dock"] = true, ["Notification Center"] = true }

local function fullscreenCovered()
  local screen = hs.screen.mainScreen():fullFrame()
  for _, w in ipairs(hs.window.list(false)) do
    local b = w.kCGWindowBounds
    if w.kCGWindowLayer >= 0 and w.kCGWindowLayer < 24 and b.X <= 0 and b.Y <= 0
      and b.Width >= screen.w and b.Height >= screen.h
      and not notFullscreen[w.kCGWindowOwnerName] then
      return true
    end
  end
  return false
end

local function updateBar()
  local covered = fullscreenCovered()
  if covered ~= barHidden then
    barHidden = covered
    hs.task.new(sketchybar, nil, { "--bar", "hidden=" .. (covered and "on" or "off") }):start()
  end
end

local filter = hs.window.filter
local barUpdate = hs.timer.delayed.new(0.35, updateBar)
fullscreenWatcher = filter.new(nil):subscribe({
  filter.windowFullscreened, filter.windowUnfullscreened,
  filter.windowFocused, filter.windowVisible, filter.windowNotVisible,
}, function() barUpdate:start() end)
-- Presentations can animate into fullscreen without a matching window event.
fullscreenTimer = hs.timer.doEvery(15, updateBar)
updateBar()

-- Linux style closing: closing the last window of an app quits it instead of leaving it running in the dock.
-- Only regular (dock) apps, menu bar/background apps are left alone.
local keepRunning = {
  ["com.apple.finder"] = true,
  ["org.hammerspoon.Hammerspoon"] = true,
}

local function quitIfWindowless(pid)
  local app = hs.application.applicationForPID(pid)
  if not app or app:kind() ~= 1 or keepRunning[app:bundleID()] then
    return
  end
  for _, w in ipairs(app:allWindows()) do
    if w:isStandard() then
      return
    end
  end
  app:kill()
end

-- global so it isn't garbage collected
quitOnLastWindow = hs.window.filter.new(nil):subscribe(hs.window.filter.windowDestroyed, function(win)
  local pid = win and win:pid()
  -- give apps a moment to open their next window (e.g. a splash screen closing)
  if pid then
    hs.timer.doAfter(1, function() quitIfWindowless(pid) end)
  end
end)
