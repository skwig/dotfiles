local wezterm = require("wezterm")
local config = wezterm.config_builder()

local function OS()
  return package.config:sub(1, 1) == "\\" and "win" or "unix"
end

local function jetbrains_mono(weight, style)
  return wezterm.font({
    family = "JetBrainsMono Nerd Font",
    weight = weight,
    style = style,
    harfbuzz_features = { "calt=0", "clig=0", "liga=0" },
  })
end

config.font = jetbrains_mono()
config.font_rules = {
  { intensity = "Bold", italic = false, font = jetbrains_mono("Bold") },
  { intensity = "Bold", italic = true, font = jetbrains_mono("Bold", "Italic") },
  { intensity = "Half", italic = false, font = jetbrains_mono("ExtraLight") },
  { intensity = "Half", italic = true, font = jetbrains_mono("ExtraLight", "Italic") },
}
config.font_size = 11
config.color_scheme = "Vs Code Dark+ (Gogh)"
config.colors = {
  tab_bar = {
    active_tab = {
      bg_color = "#1e1e1e",
      fg_color = "#c0c0c0",
    },
  },
}

config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.enable_scroll_bar = true

-- emulate vim insert mode style for easier context switching
config.default_cursor_style = "SteadyBar"

config.window_decorations = "RESIZE|TITLE"
config.window_padding = {
  left = "1cell",
  right = "1cell",
  top = "0cell",
  bottom = "0cell",
}
config.window_frame = {
  font = wezterm.font("JetBrainsMono Nerd Font", { bold = false }),
  font_size = 11,
}

if OS() == "win" then
  config.default_prog = { "pwsh" }
  config.font_size = 11
end

config.keys = {
  { key = "F", mods = "CTRL|SHIFT", action = wezterm.action.Search({ CaseInSensitiveString = "" }) },
}

return config
