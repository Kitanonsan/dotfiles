local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Use Discrete GPU
config.front_end = 'WebGpu'
config.webgpu_power_preference = 'HighPerformance'
local gpus = wezterm.gui.enumerate_gpus()
if gpus then
  for _, gpu in ipairs(gpus) do
    if gpu.backend == 'Vulkan' and gpu.device_type == 'DiscreteGpu' then
      config.webgpu_preferred_adapter = gpu
      break
    end
  end
end

-- Theme and Colors
config.color_scheme = 'iTerm2 Default'
config.font = wezterm.font("Geist Mono")
config.font_size = 11
config.colors = {
  cursor_bg = "#FFFFFF",
  cursor_border = "#FFFFFF",
}

-- Tab bar
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

return config
