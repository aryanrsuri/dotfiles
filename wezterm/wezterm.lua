local wezterm = require("wezterm")
local config = wezterm.config_builder()
local is_windows = wezterm.target_triple:find("windows", 1, true) ~= nil

-- Match the Ghostty palettes in terminal-style/{dark,light}/ghostty.conf.
config.color_schemes = {
  ["Reference Dark"] = {
    background = "#202020",
    foreground = "#e0e0e0",
    selection_bg = "#484848",
    selection_fg = "#eeeeee",
    cursor_bg = "#e0e0e0",
    cursor_border = "#e0e0e0",
    cursor_fg = "#202020",
    ansi = { "#202020", "#c77b7b", "#97bd73", "#bdbd73", "#7b9fc3", "#bd9bbd", "#79b3b3", "#e0e0e0" },
    brights = { "#999999", "#cf7f7f", "#a7cf7f", "#cfcf7f", "#7fa7cf", "#cfa7cf", "#7fbfbf", "#eeeeee" },
  },
  ["Reference Light"] = {
    background = "#fdf6e3",
    foreground = "#30332e",
    selection_bg = "#e4d9bc",
    selection_fg = "#30332e",
    cursor_bg = "#497429",
    cursor_border = "#497429",
    cursor_fg = "#fdf6e3",
    ansi = { "#292c27", "#a34646", "#53752f", "#80631c", "#426b91", "#875b80", "#367674", "#62675b" },
    brights = { "#686e61", "#b04444", "#497429", "#826319", "#3c648e", "#85567b", "#2d706e", "#454b40" },
  },
}

local appearance = wezterm.gui and wezterm.gui.get_appearance() or "Dark"
config.color_scheme = appearance:find("Dark", 1, true) and "Reference Dark" or "Reference Light"
config.font = wezterm.font(is_windows and "ComicShannsMono Nerd Font" or "ComicShanns Nerd Font")
config.font_size = 14
config.harfbuzz_features = { "calt=0", "liga=0", "dlig=0" }
config.default_cursor_style = "SteadyBlock"
config.initial_cols = 187
config.initial_rows = 72
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
config.window_background_opacity = 0.80
config.text_background_opacity = 0.80
config.hide_tab_bar_if_only_one_tab = true

if is_windows then
  -- Load the Scoop package files directly so Windows font registration is optional.
  local scoop_root = os.getenv("SCOOP") or wezterm.home_dir .. "/scoop"
  config.font_dirs = { scoop_root .. "/apps/ComicShannsMono-NF/current" }
  config.font_locator = "ConfigDirsOnly"
  config.win32_system_backdrop = "Acrylic"
  config.default_prog = { "pwsh.exe", "-NoLogo" }
  config.launch_menu = {
    { label = "Workhorse (tmux)", args = { "ssh.exe", "-t", "workhorse", "tmux new -As working" } },
  }
elseif wezterm.target_triple:find("darwin", 1, true) then
  config.macos_window_background_blur = 30
end

return config
