---@diagnostic disable: undefined-global

---------------------------------------------------------------------------
-- Variables
---------------------------------------------------------------------------
local EMACS = "^([Ee]macs)$"

local monitor_workspaces = {
	["DP-1"] = { 1, 2, 3, 4, 5 },
	["HDMI-A-1"] = { 6, 7, 8, 9, 10 },
}

-- { class, workspace }
local opaque_apps = {
	{ "org.pwmt.zathura", 1 },
	{ "org.kde.okular", 1 },
	{ "joplin-app-desktop", 1 },
	{ "jetbrains-studio", 1 },
	{ "org.kde.dolphin", 2 },
	{ "org.kde.gwenview", 2 },
	{ "easytag", 2 },
	{ "org.qutebrowser.qutebrowser", 5 },
	{ "blender", 6 },
	{ "Godot", 7 },
	{ "krita", 8 },
	{ "gimp", 8 },
	{ "PixiEditor.Desktop", 8 },
	{ "brave-browser", 9 },
	{ "vivaldi-stable", 9 },
}

local transparent_apps = {
	{ "foot", 5 },
	{ "^kitty$", 5 },
	{ "^Alacritty$", 5 },
	{ "^dev-workspace-wayland", 5 },
	{ EMACS, 10 },
}

-- name = command run when the empty scratchpad is created
local scratchpads = {
	media = "emacs-media",
	-- term = "footclient --app-id=scratch-term scratch-hx",                   -- uses foot terminal
	term = "kitty -o remember_window_size=no --class scratch-term scratch-hx", -- uses kitty terminal
	capture = "emacs-capture",
	dropdown = "emacs-dropdown",
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function emacs_rule(title, rule)
	rule.match = { class = EMACS, title = "^(" .. title .. ")$" }
	hl.window_rule(rule)
end

local function scratchpad_rule(match, name, width, height, y)
	local rule = {
		match = match,
		workspace = "special:" .. name .. " silent",
		float = true,
		size = { "monitor_w * " .. width, "monitor_h * " .. height },
	}

	if y then
		-- centered horizontally, y pixels from the top
		rule.move = { "monitor_w * " .. (1 - width) / 2, y }
	else
		rule.center = true
	end

	hl.window_rule(rule)
end

---------------------------------------------------------------------------
-- Monitors
---------------------------------------------------------------------------
-- Philips (vertical)
hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "0x0", scale = 1, transform = 3 })
-- MSI
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1080x0", scale = 1 })

-- Spares
-- Aopen: hl.monitor({ output = "DVI-D-1", mode = "1920x1080@60", position = "3000x0", scale = 1 })
-- Benq:  hl.monitor({ output = "DVI-D-1", mode = "1366x768@59.79", position = "3000x0", scale = 1,
--          reserved_area = { top = 0, bottom = 70, left = 0, right = 0 } })

---------------------------------------------------------------------------
-- Workspaces
---------------------------------------------------------------------------
for monitor, list in pairs(monitor_workspaces) do
	for _, ws in ipairs(list) do
		hl.workspace_rule({ workspace = tostring(ws), monitor = monitor, persistent = true })
	end
end

hl.workspace_rule({ workspace = "5", layout = "scrolling", layout_opts = { direction = "down" } })

---------------------------------------------------------------------------
-- App rules (general first; later rules override these)
---------------------------------------------------------------------------
for _, app in ipairs(opaque_apps) do
	hl.window_rule({ match = { class = app[1] }, opaque = true, workspace = tostring(app[2]) })
end

for _, app in ipairs(transparent_apps) do
	hl.window_rule({ match = { class = app[1] }, opacity = "0.98", workspace = tostring(app[2]) })
end

---------------------------------------------------------------------------
-- Emacs frames
---------------------------------------------------------------------------
emacs_rule("emacs-float", { float = true, center = true, workspace = "unset" })
emacs_rule("org-agenda", { workspace = 3 })
emacs_rule("org-index", { workspace = 4 })

---------------------------------------------------------------------------
-- Scratchpads
---------------------------------------------------------------------------
scratchpad_rule({ class = EMACS, title = "^(emacs-media)$" }, "media", 0.8, 0.7)
scratchpad_rule({ class = "^(scratch-term)$" }, "term", 0.8, 0.6)
scratchpad_rule({ class = EMACS, title = "^(doom-capture)$" }, "capture", 0.8, 0.7)
scratchpad_rule({ class = EMACS, title = "^(emacs-dropdown)$" }, "dropdown", 0.8, 0.9, 40)

hl.on("workspace.created", function(ws)
	for name, cmd in pairs(scratchpads) do
		if ws.name == "special:" .. name and ws.is_empty then
			hl.exec_cmd(cmd)
		end
	end
end)

---------------------------------------------------------------------------
-- Noctalia
---------------------------------------------------------------------------
hl.window_rule({
	match = { class = "dev.noctalia.Noctalia" },
	float = true,
	size = { 1080, 920 },
})

hl.layer_rule({
	name = "noctalia",
	match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
	no_anim = true,
	ignore_alpha = 0.5,
	blur = true,
	blur_popups = true,
})
