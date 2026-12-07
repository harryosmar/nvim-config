local wezterm = require 'wezterm'
local config = wezterm.config_builder()
config.color_scheme = 'Tokyo Night'
config.font_size = 14
config.scrollback_lines = 50000
config.hide_tab_bar_if_only_one_tab = true
config.audible_bell = 'Disabled'
config.default_prog = { '/bin/zsh', '-l', '-c', 'tmux new-session -A -s main' }
-- Ctrl+click opens links; mouse_reporting = true because tmux has mouse on
local act = wezterm.action
config.mouse_bindings = {
  { event = { Up = { streak = 1, button = 'Left' } },   mods = 'CTRL', mouse_reporting = true, action = act.OpenLinkAtMouseCursor },
  { event = { Down = { streak = 1, button = 'Left' } }, mods = 'CTRL', mouse_reporting = true, action = act.Nop },
}
return config
