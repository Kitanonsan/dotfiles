local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- GPU configuration
-- config.front_end = 'WebGpu'
-- config.webgpu_power_preference = 'HighPerformance'

-- General
config.color_scheme = 'iTerm2 Default'
config.font = wezterm.font("Geist Mono")
config.font_size = 11
config.colors = {
  cursor_bg = "#FFFFFF",
  cursor_border = "#FFFFFF",
}
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

return config
