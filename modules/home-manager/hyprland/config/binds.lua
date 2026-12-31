---@diagnostic disable: undefined-global

---------------------------------------------------------------------------
-- Variables
---------------------------------------------------------------------------
local mainMod = "SUPER"
local ipc = "noctalia msg "
local dirs = { h = "l", j = "d", k = "u", l = "r" }
local ws_per_monitor = 5 -- must match monitor_workspaces in rules.lua
local locked = { locked = true }
local LEFT, RIGHT = "DP-1", "HDMI-A-1"

---------------------------------------------------------------------------
-- Input
---------------------------------------------------------------------------
-- Caps Lock acts as Super. Press both Shifts to toggle Caps Lock.
hl.config({ input = { kb_options = "caps:super,shift:both_capslock" } })

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
-- "SUPER + <keys>"
local function mod(keys)
	return mainMod .. " + " .. keys
end

local function run(keys, cmd, opts)
	hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end

local function noctalia(keys, msg, opts)
	run(keys, ipc .. msg, opts)
end

-- Send a layout message, only on scrolling workspaces
local function scroll_bind(keys, get_msg)
	hl.bind(keys, function()
		local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
		if not ws or ws.tiled_layout ~= "scrolling" then
			return
		end
		local msg = get_msg()
		if msg then
			hl.dispatch(hl.dsp.layout(msg))
		end
	end)
end

-- Toggle the focused column between full and half size
local widened = {}
local function toggle_width()
	local win = hl.get_active_window()
	if not win then
		return nil
	end
	widened[win.address] = not widened[win.address]
	return widened[win.address] and "colresize 1.0" or "colresize 0.5"
end

-- Focus the next non-empty workspace on the current monitor
local function cycle_workspace(step)
	local active = hl.get_active_workspace()
	if not active then
		return
	end
	local cur = active.id
	local first = math.floor((cur - 1) / ws_per_monitor) * ws_per_monitor + 1

	for i = 1, ws_per_monitor - 1 do
		local candidate = first + (cur - first + step * i) % ws_per_monitor
		local wins = hl.get_workspace_windows(tostring(candidate))
		if wins and #wins > 0 then
			hl.dispatch(hl.dsp.focus({ workspace = candidate }))
			return
		end
	end
end

local function scratchpad(keys, name, monitor)
	hl.bind(keys, function()
		if monitor then
			hl.dispatch(hl.dsp.focus({ monitor = monitor }))
		end
		hl.dispatch(hl.dsp.workspace.toggle_special(name))
	end)
end

---------------------------------------------------------------------------
-- Applications
---------------------------------------------------------------------------
run(mod("E"), "emacs-gui-wayland")
run(mod("T"), "dev-workspace-wayland")
run(mod("U"), "emacs-org-agenda")
run(mod("W"), "emacs-org-index")
run(mod("SHIFT + E"), "emacsclient --eval '(thanos/type)'")

---------------------------------------------------------------------------
-- Scratchpads
---------------------------------------------------------------------------
scratchpad(mod("M"), "media", RIGHT)
scratchpad(mod("B"), "dropdown", LEFT)
scratchpad(mod("apostrophe"), "capture", LEFT)
scratchpad(mod("RETURN"), "term")

---------------------------------------------------------------------------
-- Window actions
---------------------------------------------------------------------------
hl.bind(mod("Q"), hl.dsp.window.close())
hl.bind(mod("V"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod("F"), hl.dsp.window.fullscreen())
hl.bind(mod("mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(mod("mouse:273"), hl.dsp.window.resize(), { mouse = true })

---------------------------------------------------------------------------
-- Focus and move: windows and monitors
---------------------------------------------------------------------------
for key, dir in pairs(dirs) do
	hl.bind(mod(key), hl.dsp.focus({ direction = dir }))
	hl.bind(mod("SHIFT + " .. key), hl.dsp.window.move({ direction = dir }))
end

hl.bind(mod("N"), hl.dsp.focus({ monitor = "r" }))
hl.bind(mod("P"), hl.dsp.focus({ monitor = "l" }))
hl.bind(mod("SHIFT + N"), hl.dsp.window.move({ monitor = "r" }))
hl.bind(mod("SHIFT + P"), hl.dsp.window.move({ monitor = "l" }))

---------------------------------------------------------------------------
-- Workspaces
---------------------------------------------------------------------------
for i = 1, 10 do
	local key = tostring(i % 10)
	hl.bind(mod(key), hl.dsp.focus({ workspace = i }))
	hl.bind(mod("SHIFT + " .. key), hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod("I"), function()
	cycle_workspace(-1)
end)
hl.bind(mod("O"), function()
	cycle_workspace(1)
end)
hl.bind(mod("BACKSLASH"), hl.dsp.focus({ workspace = "previous" }))

---------------------------------------------------------------------------
-- Scrolling layout
---------------------------------------------------------------------------
scroll_bind(mod("period"), function()
	return "move +col"
end)
scroll_bind(mod("comma"), function()
	return "move -col"
end)
scroll_bind(mod("R"), toggle_width)
scroll_bind(mod("CTRL + R"), function()
	return "colresize +conf"
end)

---------------------------------------------------------------------------
-- Noctalia shell
---------------------------------------------------------------------------
noctalia(mod("D"), "panel-toggle launcher")
noctalia(mod("S"), "panel-toggle control-center")
noctalia(mod("SHIFT + S"), "settings-toggle")
noctalia(mod("C"), "panel-toggle clipboard")
noctalia(mod("SHIFT + W"), "panel-toggle wallpaper")
noctalia("ALT + Tab", "window-switcher hold")
noctalia("ALT + SHIFT + Tab", "window-switcher hold reverse")
noctalia("Print", "screenshot-fullscreen pick")
noctalia("CTRL + Print", "screenshot-fullscreen all")

---------------------------------------------------------------------------
-- Session
---------------------------------------------------------------------------
noctalia(mod("CTRL + L"), "session lock")
noctalia(mod("X"), "panel-toggle session") -- logout / reboot / shutdown menu
hl.bind(mod("CTRL + Q"), hl.dsp.exit())

---------------------------------------------------------------------------
-- Media keys (work while locked)
---------------------------------------------------------------------------
noctalia("XF86AudioRaiseVolume", "volume-up", locked)
noctalia("XF86AudioLowerVolume", "volume-down", locked)
noctalia("XF86AudioMute", "volume-mute", locked)
run("XF86AudioNext", "playerctl next", locked)
run("XF86AudioPrev", "playerctl previous", locked)
run("XF86AudioPlay", "playerctl play-pause", locked)
run("XF86AudioPause", "playerctl play-pause", locked)
