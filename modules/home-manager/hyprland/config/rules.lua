---@diagnostic disable: undefined-global

-- Monitors
-- LG
hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
-- Philips
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1, transform = 3 })
--  Aopen
-- hl.monitor({ output = "DVI-D-1", mode = "1920x1080@60", position = "3000x0", scale = 1 })
-- Benq
hl.monitor({
	output = "DVI-D-1",
	mode = "1366x768@59.79",
	position = "3000x0",
	scale = 1,
	reserved_area = { top = 0, bottom = 70, left = 0, right = 0 },
})

-- Workspaces per monitor
local monitor_workspaces = {
	["HDMI-A-1"] = { 1, 2, 3, 4, 5 },
	["DVI-D-1"] = { 6, 7, 8, 9, 10 },
}

for monitor, list in pairs(monitor_workspaces) do
	for _, ws in ipairs(list) do
		hl.workspace_rule({ workspace = tostring(ws), monitor = monitor, persistent = true })
	end
end

-- Noctalia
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

-- Opaque apps: { class, workspace }
local opaque_apps = {
	{ "org.pwmt.zathura", 1 },
	{ "org.kde.okular", 1 },
	{ "joplin-app-desktop", 1 },
	{ "jetbrains-studio", 1 },
	{ "dev.zed.Zed", 1 },
	{ "org.kde.gwenview", 2 },
	{ "easytag", 2 },
	{ "org.kde.dolphin", 3 },
	{ "vivaldi-stable", 5 },
	{ "krita", 6 },
	{ "blender", 7 },
	{ "PixiEditor.Desktop", 7 },
	{ "brave-browser", 8 },
	{ "org.qutebrowser.qutebrowser", 9 },
}

for _, app in ipairs(opaque_apps) do
	hl.window_rule({ match = { class = app[1] }, opaque = true, workspace = tostring(app[2]) })
end

-- Transparent apps: { class, workspace }
local transparent_apps = {
	{ "foot", 4 },
	{ "^kitty$", 4 },
	{ "^Alacritty$", 8 },
	{ "^([Ee]macs)$", 10 },
}

for _, app in ipairs(transparent_apps) do
	hl.window_rule({ match = { class = app[1] }, opacity = "0.82", workspace = tostring(app[2]) })
end

-- Emacs floating scratchpad: must come AFTER the loop so it overrides workspace 10
hl.window_rule({
	match = { class = "^([Ee]macs)$", title = "^(emacs-float)$" },
	float = true,
	center = true,
	workspace = "unset",
})
