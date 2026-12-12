-- utility functions
local function layout_bind(bind_table)
	return function()
		local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
		if not workspace then
			return
		end
		local layout = workspace.tiled_layout
		if bind_table[layout] then
			hl.dispatch(bind_table[layout])
		end
	end
end

-- applications
o.bind("SUPER + RETURN", "Terminal", o.launch_terminal())
o.bind("SUPER + SPACE", "Launcher", { menu = "root" })
o.bind("SUPER + A", "Anki", "anki")
o.bind("SUPER + E", "File manager", { omarchy = "nautilus" })
o.bind("SUPER + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + B", "Browser (private)", { omarchy = "browser --private" })
o.bind("SUPER + ALT + B", "Chrome (private)", "google-chrome-stable --incognito")
o.bind("SUPER + SHIFT + N", "Editor", { omarchy = "editor" })
o.bind("SUPER + SHIFT + SLASH", "Passwords", { omarchy = "1password" })
o.bind("SUPER + CTRL + E", "Emojis", { panel = "omarchy.emojis" })
o.bind("SUPER + SLASH", "Keybindings", "omarchy-menu-keybindings")

-- focus
o.bind("SUPER + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.bind("SUPER + J", "Focus on below window", hl.dsp.focus({ direction = "d" }))
o.bind("SUPER + K", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))

-- move windows
o.bind(
	"SUPER + SHIFT + H",
	"Swap window to the left",
	layout_bind({
		scrolling = hl.dsp.layout("swapcol l"),
		dwindle = hl.dsp.window.swap({ direction = "l" }),
	})
)
o.bind("SUPER + SHIFT + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))
o.bind("SUPER + SHIFT + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind(
	"SUPER + SHIFT + L",
	"Swap window to the right",
	layout_bind({
		scrolling = hl.dsp.layout("swapcol r"),
		dwindle = hl.dsp.window.swap({ direction = "r" }),
	})
)
o.bind(
	"SUPER + SHIFT + ALT + H",
	"Split window to the left",
	layout_bind({
		scrolling = hl.dsp.layout("consume_or_expel prev"),
		dwindle = hl.dsp.layout("togglesplit"),
	})
)
o.bind(
	"SUPER + SHIFT + ALT + L",
	"Split window to the right",
	layout_bind({
		scrolling = hl.dsp.layout("consume_or_expel next"),
		dwindle = hl.dsp.layout("swapsplit"),
	})
)

-- workspaces
for workspace = 1, 10 do
	local key = "code:" .. tostring(workspace + 9)
	o.bind("SUPER + " .. key, "Switch to workspace " .. workspace, o.workspaces.focus(workspace))
	o.bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. workspace, o.workspaces.move_window(workspace))
end

-- window state
o.bind("SUPER + W", "Close window", hl.dsp.window.close())
o.bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.bind("SUPER + SHIFT + F", "Full width", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.bind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + D", "Toggle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("SUPER + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop")
o.bind("SUPER + BACKSPACE", "Toggle transparency on a window", "omarchy-hyprland-window-transparency-toggle")

-- resize (code:20 = minus, code:21 = equal/plus)
o.bind("SUPER + code:21", "Grow window width", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
o.bind("SUPER + code:20", "Shrink window width", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
o.bind("SUPER + SHIFT + code:21", "Grow window height", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
o.bind("SUPER + SHIFT + code:20", "Shrink window height", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))

-- mouse
o.bind("SUPER + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
o.bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- input language
o.bind("SUPER + I", "Switch input language", "omarchy-input-method cycle")
o.bind("SUPER + SHIFT + I", "Switch input language back", "omarchy-input-method cycle back")

-- capture
o.bind("PRINT", "Screenshot", "omarchy-capture-screenshot")
o.bind("SUPER + CTRL + ALT + C", "Screenshot", "omarchy-capture-screenshot")
o.bind("SUPER + CTRL + C", "Capture menu", { menu = "capture" })
o.bind("ALT + PRINT", "Screenrecording", "omarchy-capture-screenrecording --stop-recording || omarchy-menu toggle trigger.capture.screenrecord")
o.bind("SUPER + ALT + code:34", "Make webcam overlay smaller", "omarchy-capture-webcam-resize smaller")
o.bind("SUPER + ALT + code:35", "Make webcam overlay larger", "omarchy-capture-webcam-resize larger")
o.bind("SUPER + PRINT", "Color picker", "pkill hyprpicker || hyprpicker -a")
o.bind("SUPER + CTRL + PRINT", "Extract text (OCR) from screenshot", "omarchy-capture-text")
o.bind("SUPER + SHIFT + P", "Extract Japanese text (OCR)", "omarchy-capture-text-japanese")

-- keyboard control for the screenshot region picker, active only while it is on screen
local selection_layers = 0
local selection_keys = {
	["RETURN"] = "--take-window",
	["CTRL + RETURN"] = "--take-fullscreen",
	["TAB"] = "--select-window next",
	["CTRL + TAB"] = "--select-window prev",
	["LEFT"] = "--select-window left",
	["RIGHT"] = "--select-window right",
	["UP"] = "--select-window up",
	["DOWN"] = "--select-window down",
}
local selection_binds = {}

local function selection_bind_alive(keybind)
	return keybind ~= nil and tostring(keybind) ~= "HL.Keybind(expired)"
end

hl.on("layer.opened", function(layer)
	if layer.namespace == "selection" then
		selection_layers = selection_layers + 1
		if selection_layers == 1 then
			for keys, mode in pairs(selection_keys) do
				if not selection_bind_alive(selection_binds[keys]) then
					selection_binds[keys] = hl.bind(keys, hl.dsp.exec_cmd("omarchy-capture-region " .. mode))
				end
				selection_binds[keys]:set_enabled(true)
			end
		end
	end
end)

hl.on("layer.closed", function(layer)
	if layer.namespace == "selection" and selection_layers > 0 then
		selection_layers = selection_layers - 1
		if selection_layers == 0 then
			for _, keybind in pairs(selection_binds) do
				if selection_bind_alive(keybind) then
					keybind:set_enabled(false)
				end
			end
		end
	end
end)

-- media keys
o.bind("XF86AudioRaiseVolume", "Volume up", { audio = "raise" }, { locked = true, repeating = true })
o.bind("XF86AudioLowerVolume", "Volume down", { audio = "lower" }, { locked = true, repeating = true })
o.bind("XF86AudioMute", "Mute", { audio = "mute-toggle" }, { locked = true })
o.bind("XF86AudioMicMute", "Mute microphone", "omarchy-audio-input-mute", { locked = true })
o.bind("XF86MonBrightnessUp", "Brightness up", { brightness = "raise" }, { locked = true, repeating = true })
o.bind("XF86MonBrightnessDown", "Brightness down", { brightness = "lower" }, { locked = true, repeating = true })
o.bind("XF86KbdBrightnessUp", "Keyboard brightness up", "omarchy-brightness-keyboard up", { locked = true, repeating = true })
o.bind("XF86KbdBrightnessDown", "Keyboard brightness down", "omarchy-brightness-keyboard down", { locked = true, repeating = true })
o.bind("XF86AudioPlay", "Play", { ipc = "media.playPause" }, { locked = true })
o.bind("XF86AudioPause", "Pause", { ipc = "media.playPause" }, { locked = true })
o.bind("XF86AudioNext", "Next track", { ipc = "media.next" }, { locked = true })
o.bind("XF86AudioPrev", "Previous track", { ipc = "media.previous" }, { locked = true })
