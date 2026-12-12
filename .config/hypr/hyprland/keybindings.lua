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

bind(main_mod .. " + Q", window.close(), {
	transparent = true,
	submap_universal = true,
	description = "Close window",
})

bind(main_mod .. " + F", function()
	local win = hl.get_active_window()

	if win == nil then
		hl.dispatch(
			hl.dsp.exec_raw("notify-send -t 2000 'Nothing to fullscreen, you dummy!'")
		)
	else
		hl.dispatch(window.fullscreen({ mode = "fullscreen" }))
	end
end, { description = "Toggle fullscreen" })

bind(main_mod .. " + V", function()
	local win = hl.get_active_window()

	if win == nil then
		-- hl.exec_cmd('notify-send -t 2000 "Nothing can\'t be float!"')
		dispatch(hl.dsp.exec_raw('notify-send -t 2000 "Nothing can\'t be float!"'))
	elseif win.floating then
		dispatch(window.float({ action = "unset" }))
	else
		dispatch(window.float({ action = "set" }))
		dispatch(window.resize({ x = 1760, y = 990 }))
		dispatch(window.center())
	end
end, { description = "Toggle floating" })

-- Layout
bind(main_mod .. " + P", window.pseudo())
bind(main_mod .. " + D", hl.dsp.layout("togglesplit"), {
	description = "Toggle split",
}) -- dwindle only

-- Utils
bind(main_mod .. "+ SHIFT + P", hl.dsp.exec_cmd(color_picker))
bind(main_mod .. "+ SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
bind(main_mod .. " + E", hl.dsp.exec_cmd(file_manager))
bind(main_mod .. " + T", hl.dsp.exec_cmd(terminal))

-- Gamemode
hl.bind(main_mod .. " + F1", function()
	local game_mode = (hl.get_config("animations.enabled") == false)

	if game_mode then
		hl.exec_cmd("hyprctl reload")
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
end, { description = "Toggle Gamemode" })

-- Pass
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

bind(main_mod .. "+ RETURN", hl.dsp.exec_raw("~/.chameleon/bin/chameleon-launcher -t"))

-- Screenshot
bind("Print", hl.dsp.exec_cmd("grim - | wl-copy"))
bind(
	"SHIFT + Print",
	hl.dsp.exec_cmd('grim -g "$(slurp -w 1 -c 000000ff -b 00000080)" - | wl-copy')
)

--- Moves focus
---@param direction string
---@return HL.Dispatcher
local function move_focus(direction)
	local active = hl.get_active_window()

	if active == nil then
		if direction == "left" then
			return focus({ workspace = "r-1" })
		elseif direction == "right" then
			return focus({ workspace = "r+1" })
		end

		return hl.dsp.no_op()
	end

	local before = active.address

	dispatch(focus({ direction = direction }))

	local after = hl.get_active_window()

	if after ~= nil and after.address == before then
		if direction == "left" then
			return focus({ workspace = "r-1" })
		elseif direction == "right" then
			return focus({ workspace = "r+1" })
		end
	end

	return hl.dsp.no_op()
end

-- Move focus
bind(main_mod .. " + H", move_focus("left"))
bind(main_mod .. " + J", move_focus("down"))
bind(main_mod .. " + K", move_focus("up"))
bind(main_mod .. " + L", move_focus("right"))

-- Swap window
bind(main_mod .. "+ SHIFT + H", window.swap({ direction = "left" }))
bind(main_mod .. "+ SHIFT + J", window.swap({ direction = "down" }))
bind(main_mod .. "+ SHIFT + K", window.swap({ direction = "up" }))
bind(main_mod .. "+ SHIFT + L", window.swap({ direction = "right" }))

--- Resizes window
---@param x number
---@param y number
---@return HL.Dispatcher
local function resize_relative(x, y)
	return window.resize({ x = x, y = y, relative = true })
end

bind(main_mod .. "+ CTRL + H", resize_relative(-24, 0), { repeating = true })
bind(main_mod .. "+ CTRL + J", resize_relative(0, 24), { repeating = true })
bind(main_mod .. "+ CTRL + K", resize_relative(0, -24), { repeating = true })
bind(main_mod .. "+ CTRL + L", resize_relative(24, 0), { repeating = true })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(main_mod .. " + " .. key, focus({ workspace = i }))
	hl.bind(main_mod .. " + SHIFT + " .. key, window.move({ workspace = i }))
end

-- Move active window silent
bind(main_mod .. "+ PAGE_DOWN", window.move({ workspace = "r-1", follow = false }))
bind(main_mod .. "+ PAGE_UP", window.move({ workspace = "r+1", follow = false }))

-- Example special workspace (scratchpad)
bind(main_mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
bind(main_mod .. " + SHIFT + S", window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
bind(main_mod .. " + mouse_left", focus({ workspace = "r-1" }))
bind(main_mod .. " + mouse_right", focus({ workspace = "r+1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind(main_mod .. " + mouse:272", window.drag(), { mouse = true })
bind(main_mod .. " + mouse:273", window.resize(), { mouse = true })

hl.bind("SUPER + Tab", function()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.bring_to_top())
end, {
	description = "To switch between windows in a floating workspace",
})

-- Laptop multimedia keys for volume
bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)

bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
