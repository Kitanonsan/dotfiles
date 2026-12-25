local wezterm = require 'wezterm'
local mux = wezterm.mux
local config = wezterm.config_builder()

wezterm.on('gui-startup', function(cmd)
  local tab, pane, window = mux.spawn_window(cmd or {})
  window:gui_window():maximize()
end)

config.color_scheme = 'iTerm2 Default'
config.colors = {
    tab_bar = {
	active_tab = {
	    bg_color = '#000000',
	    fg_color = '#FFFFFF',
	},
    },
}

config.font = wezterm.font 'GeistMono Nerd Font'
config.font_size = 11

config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

return config
