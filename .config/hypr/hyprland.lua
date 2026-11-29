local terminal = "alacritty"
local menu = "wofi --show drun"

local mainMod = "SUPER"

hl.env("XCURSOR_THEME", "RoséPine")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("XDG_SESSION_TYPE", "wayland")

hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        
	col = {
            active_border   = { colors = {"rgba(eb6f92ff)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(403d52ff)",
        },

	allow_tearing = false,
        layout = "dwindle",

        border_size = 2,
    },


    decoration = {
        rounding = 0,

        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = false,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },

        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = false,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        disable_hyprland_logo = true,
    },

    input = {
        kb_layout = "latam",

        follow_mouse = 0,
        sensitivity = 0,

        touchpad = {
            natural_scroll = false,
        },
    },

    cursor = {
        no_hardware_cursors = true,
    },
})

hl.device({
    name = "epic-mouse-v1",
    sensitivity = -0.5,
})

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("/usr/libexec/hyprpolkitagent")
    hl.exec_cmd("pipewire")
    hl.exec_cmd("pulseaudio --start")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")

    hl.exec_cmd(
        "swaybg -o '*' -i $HOME/Images/1.png -m fill"
    )
end)

hl.window_rule({
    match = {
        class = ".*",
    },

    suppress_event = "maximize",
})

hl.window_rule({
    match = {
        class = "^xwaylandvideobridge$",
    },

    opacity = "0 override",
    no_anim = true,
    no_initial_focus = true,
    max_size = { 1, 1 },
    no_blur = true,
})

hl.bind(
    mainMod .. " + SHIFT + Print",
    hl.dsp.exec_cmd("hyprshot -m region -o ~/Images/Screenshot")
)

hl.bind(
    mainMod .. " + Print",
    hl.dsp.exec_cmd("hyprshot -m output -o ~/Images/Screenshot")
)

hl.bind(
    mainMod .. " + RETURN",
    hl.dsp.exec_cmd(terminal)
)

hl.bind(
    mainMod .. " + D",
    hl.dsp.exec_cmd(menu)
)

hl.bind(
    mainMod .. " + W",
    hl.dsp.window.close()
)

hl.bind(
    mainMod .. " + SHIFT + Q",
    hl.dsp.exit()
)

hl.bind(
    mainMod .. " + S",
    hl.dsp.window.float()
)

hl.bind(
    mainMod .. " + U",
    hl.dsp.window.pseudo()
)

hl.bind(
    mainMod .. " + J",
    hl.dsp.layout("togglesplit")
)

hl.bind(
    mainMod .. " + LEFT",
    hl.dsp.focus({ direction = "l" })
)

hl.bind(
    mainMod .. " + RIGHT",
    hl.dsp.focus({ direction = "r" })
)

hl.bind(
    mainMod .. " + UP",
    hl.dsp.focus({ direction = "u" })
)

hl.bind(
    mainMod .. " + DOWN",
    hl.dsp.focus({ direction = "d" })
)

for i = 1, 9 do
    hl.bind(
        mainMod .. " + " .. i,
        hl.dsp.focus({ workspace = tostring(i) })
    )

    hl.bind(
        mainMod .. " + SHIFT + " .. i,
        hl.dsp.window.move({ workspace = tostring(i) })
    )
end

hl.bind(
    mainMod .. " + 0",
    hl.dsp.focus({ workspace = "10" })
)

hl.bind(
    mainMod .. " + SHIFT + 0",
    hl.dsp.window.move({ workspace = "10" })
)

hl.bind(
    mainMod .. " + I",
    hl.dsp.workspace.toggle_special("magic")
)

hl.bind(
    mainMod .. " + SHIFT + S",
    hl.dsp.window.move({ workspace = "special:magic" })
)

hl.bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "e+1" })
)

hl.bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "e-1" })
)

hl.bind(
    mainMod .. " + mouse:272",
    hl.dsp.window.drag()
)

hl.bind(
    mainMod .. " + mouse:273",
    hl.dsp.window.resize()
)


hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
    )
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
    )
)
