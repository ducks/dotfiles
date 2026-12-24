-- Hyprland main config with Gruvbox colors (0.55+; older versions read
-- hyprland.conf). This is a dotter template: keep nested table braces apart.

local mod = "{{ MOD }}"
local terminal = "wezterm start"
local launcher = "wofi --show drun"

local function run(keys, cmd)
    hl.bind(keys, hl.dsp.exec_cmd(cmd))
end

-- Startup programs
hl.on("hyprland.start", function()
    for _, cmd in ipairs({
        "waybar", "dunst", "nm-applet", "blueman-applet", "hyprpaper", "hypridle",
    }) do
        hl.exec_cmd(cmd)
    end
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("BROWSER", "librewolf")

-- Keybindings
run(mod .. " + Return", terminal)
run(mod .. " + D", launcher)
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))

-- Move focus, or the window with SHIFT
for key, direction in pairs({ h = "left", l = "right", k = "up", j = "down" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- Workspace switching
for i = 1, 5 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
end
hl.bind("CTRL + h", hl.dsp.focus({ workspace = "r-1" }))
hl.bind("CTRL + l", hl.dsp.focus({ workspace = "r+1" }))

-- Volume
run("F10", "pamixer -t")
run("F11", "pamixer -d 5")
run("F12", "pamixer -i 5")

run("Print", "hyprshot -m region -o ~/Pictures")
hl.bind(mod .. " + M", hl.dsp.layout("togglemaster"))
run(mod .. " + S", "bash ~/.config/waybar/toggle-stats.sh")
run(mod .. " + Q", "bash ~/.config/hypr/scripts/hypr-confirm-close")

-- The Big Button (Keychron Q0 Mini; F13 arrives as XF86Tools on this stack)
run("XF86Tools", "bash ~/.config/hypr/scripts/big-button")

-- Uses the per-machine MONITOR variable (.dotter/local.toml) if set,
-- otherwise falls back to auto-detection at MONITOR_SCALE.
local output, mode, position, scale =
    ("{{#if MONITOR}}{{ MONITOR }}{{else}},preferred,auto,{{ MONITOR_SCALE }}{{/if}}")
        :match("^([^,]*),([^,]*),([^,]*),([^,]*)$")
hl.monitor({ output = output, mode = mode, position = position, scale = scale })

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        layout = "dwindle",
        col = {
            active_border = { colors = { "rgba(d79921ff)", "rgba(fe8019ff)" }, angle = 45 },
            inactive_border = "rgba(928374aa)",
        },
    },
    decoration = {
        rounding = 0,
        blur = { enabled = false },
    },
    input = {
        kb_layout = "us,se",
        kb_variant = ",us",
        kb_options = "caps:escape, grp:rctrl_toggle",
        follow_mouse = 1,
        touchpad = { natural_scroll = false },
    },
    animations = { enabled = false },
})
