local bind = hl.bind
local window = hl.dsp.window
local focus = hl.dsp.focus
local dispatch = hl.dispatch
local send_shortcut = hl.dsp.send_shortcut

local apps = require("hyprland.apps")
local terminal = apps.terminal
local file_manager = apps.file_manager
local color_picker = apps.color_picker

local main_mod = "SUPER"

-- Helpers ---------------------------------------------------------------------

--- Shows a desktop notification.
---@param message string
---@param timeout number? Timeout in milliseconds (default: 2000).
---@return HL.Dispatcher
local function notify(message, timeout)
	timeout = timeout or 2000
	return hl.dsp.exec_raw(string.format("notify-send -t %d %q", timeout, message))
end

-- Window management -----------------------------------------------------------

bind(main_mod .. " + Q", window.close(), {
	transparent = true,
	submap_universal = true,
	description = "Close window",
})

local cant_fullscreen = notify("Nothing to fullscreen, you dummy!")

bind(main_mod .. " + F", function()
	local win = hl.get_active_window()

	if win == nil then
		dispatch(cant_fullscreen)
	else
		dispatch(window.fullscreen())
	end
end, { description = "Toggle fullscreen" })

local cant_float = notify("Nothing can't be float!")

bind(main_mod .. " + V", function()
	local win = hl.get_active_window()

	if win == nil then
		dispatch(cant_float)
	elseif win.floating then
		dispatch(window.float({ action = "unset" }))
	else
		dispatch(window.float({ action = "set" }))
		dispatch(window.resize({ x = 1760, y = 990 }))
		dispatch(window.center())
	end
end, { description = "Toggle floating" })

bind(main_mod .. " + P", window.pseudo(), { description = "Toggle pseudo-tile" })

-- dwindle only
bind(main_mod .. " + D", hl.dsp.layout("togglesplit"), {
	description = "Toggle split",
})

bind(main_mod .. " + Tab", function()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { description = "Switch between windows in a workspace" })

-- Applications ----------------------------------------------------------------

bind(
	main_mod .. " + RETURN",
	hl.dsp.exec_raw("~/.chameleon/bin/chameleon-launcher -t"),
	{ description = "Open launcher" }
)

bind(main_mod .. " + T", hl.dsp.exec_cmd(terminal), {
	description = "Open terminal",
})

bind(
	main_mod .. " + E",
	hl.dsp.exec_cmd(file_manager),
	{ description = "Open file manager" }
)

bind(
	main_mod .. " + SHIFT + P",
	hl.dsp.exec_cmd(color_picker),
	{ description = "Pick a color" }
)

bind(main_mod .. " + ALT + L", hl.dsp.exec_cmd("hyprlock"), {
	description = "Lock screen",
})

-- Screenshots -----------------------------------------------------------------

bind(
	"Print",
	hl.dsp.exec_cmd("grim - | wl-copy"),
	{ description = "Screenshot: full screen" }
)

bind(
	"SHIFT + Print",
	hl.dsp.exec_cmd('grim -g "$(slurp -w 1 -c 000000ff -b 00000080)" - | wl-copy'),
	{ description = "Screenshot: region" }
)

-- Focus -----------------------------------------------------------------------

--- Moves focus
---@param direction string
local function move_focus(direction)
	local active = hl.get_active_window()

	if active == nil then
		if direction == "left" then
			dispatch(focus({ workspace = "r-1" }))
		elseif direction == "right" then
			dispatch(focus({ workspace = "r+1" }))
		end

	else
		local before = active.address
		dispatch(focus({ direction = direction }))
		local after = hl.get_active_window()

		if after ~= nil and after.address == before then
			if direction == "left" then
				dispatch(focus({ workspace = "r-1" }))
			elseif direction == "right" then
				dispatch(focus({ workspace = "r+1" }))
			end
		end
	end
end

bind(main_mod .. " + H", function()
	move_focus("left")
end, { description = "Focus left" })
bind(main_mod .. " + J", function()
	move_focus("down")
end, { description = "Focus down" })
bind(main_mod .. " + K", function()
	move_focus("up")
end, { description = "Focus up" })
bind(main_mod .. " + L", function()
	move_focus("right")
end, { description = "Focus right" })

-- Move windows ----------------------------------------------------------------

local function move_to_next_workspace_start()
	local wins = hl.get_windows({ workspace = "r+1" })

	if #wins == 0 then
		dispatch(window.move({ workspace = "r+1" }))
		return
	end

	local leftmost = wins[1]
	for _, w in ipairs(wins) do
		if w.at.x < leftmost.at.x then
			leftmost = w
		end
	end

	dispatch(window.move({ workspace = "r+1" }))
	dispatch(window.swap({ target = leftmost }))
end

local function move_to_prev_workspace_end()
	local wins = hl.get_windows({ workspace = "r-1" })

	if #wins == 0 then
		dispatch(window.move({ workspace = "r-1" }))
		return
	end

	local rightmost = wins[1]
	for _, w in ipairs(wins) do
		if w.at.x > rightmost.at.x then
			rightmost = w
		end
	end

	dispatch(window.move({ workspace = "r-1" }))
	dispatch(window.swap({ target = rightmost }))
end

--- Swaps window with neighbor; if none on left/right, moves to adjacent workspace
---@param direction string
local function swap_window(direction)
	local initial = hl.get_active_window()

	if initial ~= nil then
		local initial_pos = initial.at

		dispatch(window.swap({ direction = direction }))
		local after = hl.get_active_window()

		if after == nil then
			return
		end

		local after_pos = after.at

		local swapped = after.address == initial.address
			and (after_pos.x ~= initial_pos.x or after_pos.y ~= initial_pos.y)

		if not swapped then
			if direction == "left" then
				move_to_prev_workspace_end()
			elseif direction == "right" then
				move_to_next_workspace_start()
			end
		end
	end
end

bind(main_mod .. " + SHIFT + H", function()
	swap_window("left")
end, { description = "Swap window left" })
bind(main_mod .. " + SHIFT + J", function()
	swap_window("down")
end, { description = "Swap window down" })
bind(main_mod .. " + SHIFT + K", function()
	swap_window("up")
end, { description = "Swap window up" })
bind(main_mod .. " + SHIFT + L", function()
	swap_window("right")
end, { description = "Swap window right" })

-- Resize ----------------------------------------------------------------------

--- Resizes window
---@param x number
---@param y number
---@return HL.Dispatcher
local function resize_relative(x, y)
	return window.resize({ x = x, y = y, relative = true })
end

bind(main_mod .. " + CTRL + H", resize_relative(-24, 0), {
	repeating = true,
	description = "Shrink width",
})
bind(main_mod .. " + CTRL + J", resize_relative(0, 24), {
	repeating = true,
	description = "Grow height",
})
bind(main_mod .. " + CTRL + K", resize_relative(0, -24), {
	repeating = true,
	description = "Shrink height",
})
bind(main_mod .. " + CTRL + L", resize_relative(24, 0), {
	repeating = true,
	description = "Grow width",
})

-- Workspaces ------------------------------------------------------------------

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0

	bind(main_mod .. " + " .. key, focus({ workspace = i }), {
		description = "Switch to workspace " .. i,
	})
	bind(main_mod .. " + SHIFT + " .. key, window.move({ workspace = i }), {
		description = "Move window to workspace " .. i,
	})
end

-- Move active window silent
bind(
	main_mod .. " + PAGE_DOWN",
	window.move({ workspace = "r-1", follow = false }),
	{ description = "Move window to previous workspace (silent)" }
)
bind(
	main_mod .. " + PAGE_UP",
	window.move({ workspace = "r+1", follow = false }),
	{ description = "Move window to next workspace (silent)" }
)

-- Example special workspace (scratchpad)
bind(main_mod .. " + S", hl.dsp.workspace.toggle_special("magic"), {
	description = "Toggle scratchpad",
})
bind(main_mod .. " + SHIFT + S", window.move({ workspace = "special:magic" }), {
	description = "Move window to scratchpad",
})

-- Scroll through workspaces
-- Horizontal side-scroll (Logitech MX Master), not mouse clicks
bind(main_mod .. " + mouse_left", focus({ workspace = "r-1" }), {
	description = "Previous workspace (side scroll)",
})
bind(main_mod .. " + mouse_right", focus({ workspace = "r+1" }), {
	description = "Next workspace (side scroll)",
})

-- Mouse -----------------------------------------------------------------------

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind(main_mod .. " + mouse:272", window.drag(), {
	mouse = true,
	description = "Drag window",
})
bind(main_mod .. " + mouse:273", window.resize(), {
	mouse = true,
	description = "Resize window",
})

-- App passthrough -------------------------------------------------------------

bind(
	main_mod .. " + F10",
	hl.dsp.pass({
		window = "class:^(com\\.obsproject\\.Studio)$",
	}),
	{
		description = "Start/Stop Recording",
	}
)

bind(
	main_mod .. " + M",
	send_shortcut({
		mods = "CTRL + SHIFT",
		key = "M",
		window = "class:^(discord)$",
	}),
	{
		transparent = true,
		submap_universal = true,
		description = "Discord Mic",
	}
)

-- System / media --------------------------------------------------------------
local game_mode = false

bind(main_mod .. " + F1", function()
	if game_mode then
		hl.dispatch(hl.dsp.reload_config())
		return
	end

	hl.config({
		general = {
			gaps_in = 0,
			gaps_out = 0,
			border_size = 0,
		},
		animations = {
			enabled = false,
		},
		input = {
			kb_options = "grp:shifts_toggle",
		},
		decoration = {
			shadow = { enabled = false },
			blur = { enabled = false },
			rounding = 0,
		},
	})

	game_mode = true
end, { description = "Toggle Gamemode" })

-- Laptop multimedia keys for volume
bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true, description = "Volume up" }
)

bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true, description = "Volume down" }
)
