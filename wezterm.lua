local wezterm = require("wezterm")
local act = wezterm.action

local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find("windows") ~= nil
local is_macos = wezterm.target_triple:find("apple") ~= nil

-- =========================================================
-- Shell
-- =========================================================

config.default_cwd = wezterm.home_dir

if is_windows then
  config.allow_win32_input_mode = false
  config.default_prog = {
    [[C:\Program Files\PowerShell\7\pwsh.exe]],
    "-NoLogo",
  }
elseif is_macos then
  config.default_prog = {
    "/bin/zsh",
    "-l",
  }
end

-- =========================================================
-- Rendering and fonts
-- =========================================================

-- Use WebGPU for GPU-accelerated rendering.
config.front_end = "WebGpu"
config.webgpu_power_preference = "HighPerformance"

config.font = wezterm.font_with_fallback({
  {
    family = "Cascadia Code",
    weight = "Regular",
    harfbuzz_features = { "calt=1", "liga=1" },
  },
  is_macos and "PingFang SC" or "Microsoft YaHei UI",
})

config.font_size = is_macos and 15.0 or 12.5
config.line_height = 1.08
config.cell_width = 1.0

config.default_cursor_style = "SteadyBar"

config.max_fps = 120
config.animation_fps = 1

-- Keep xterm-256color for broad local and SSH compatibility.
config.term = "xterm-256color"

-- =========================================================
-- Window and tab bar
-- =========================================================

config.initial_cols = 120
config.initial_rows = 32

config.window_padding = {
  left = 10,
  right = 14,
  top = 8,
  bottom = 8,
}

config.adjust_window_size_when_changing_font_size = false
config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
config.integrated_title_button_alignment = is_macos and "Left" or "Right"
config.integrated_title_button_style = is_macos and "MacOsNative" or "Windows"

config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = true
config.tab_max_width = 32
config.mouse_wheel_scrolls_tabs = false
config.prefer_to_spawn_tabs = true

config.scrollback_lines = 3000
config.enable_scroll_bar = true
config.min_scroll_bar_height = "1cell"
config.audible_bell = "Disabled"
config.visual_bell = {
  fade_in_function = "EaseIn",
  fade_in_duration_ms = 80,
  fade_out_function = "EaseOut",
  fade_out_duration_ms = 80,
}
config.hide_mouse_cursor_when_typing = true
config.automatically_reload_config = true
config.check_for_updates = true

config.status_update_interval = 120000

-- =========================================================
-- Colors
-- =========================================================

config.colors = {
  foreground = "#c8d3f5",
  background = "#11121d",

  cursor_bg = "#c8d3f5",
  cursor_fg = "#11121d",
  cursor_border = "#c8d3f5",

  selection_fg = "#c8d3f5",
  selection_bg = "#2d3f76",

  scrollbar_thumb = "#3b4261",
  split = "#545c7e",

  ansi = {
    "#191a2a",
    "#ff757f",
    "#c3e88d",
    "#ffc777",
    "#82aaff",
    "#c099ff",
    "#86e1fc",
    "#c8d3f5",
  },

  brights = {
    "#828bb8",
    "#ff8d94",
    "#c7fb6d",
    "#ffd8ab",
    "#9ab8ff",
    "#caabff",
    "#b2ebff",
    "#ffffff",
  },

  tab_bar = {
    background = "#0d0e16",

    active_tab = {
      bg_color = "#82aaff",
      fg_color = "#11121d",
      intensity = "Bold",
    },

    inactive_tab = {
      bg_color = "#191a2a",
      fg_color = "#828bb8",
    },

    inactive_tab_hover = {
      bg_color = "#222436",
      fg_color = "#c8d3f5",
    },

    new_tab = {
      bg_color = "#0d0e16",
      fg_color = "#828bb8",
    },

    new_tab_hover = {
      bg_color = "#222436",
      fg_color = "#c8d3f5",
    },
  },
}

local function basename(path)
  if not path or path == "" then
    return nil
  end

  return path:gsub("[/\\]+$", ""):match("([^/\\]+)$") or path
end

wezterm.on("update-right-status", function(window, pane)
  local segments = {}
  local process = basename(pane:get_foreground_process_name())
  local cwd_uri = pane:get_current_working_dir()
  local cwd = cwd_uri and basename(cwd_uri.file_path)
  local time = wezterm.strftime("%Y-%m-%d %H:%M")

  if process then
    table.insert(segments, process)
  end

  if cwd then
    table.insert(segments, cwd)
  end

  table.insert(segments, time)

  window:set_right_status(wezterm.format({
    { Foreground = { Color = "#828bb8" } },
    { Text = "  " .. table.concat(segments, "  ") .. " " },
  }))
end)

-- =========================================================
-- Unified Windows/macOS key bindings
-- =========================================================

local function in_codex(pane)
  if is_macos then
    return basename(pane:get_foreground_process_name()) == "codex"
  end

  -- Windows 上 WezTerm 可能把 Codex 启动的 MCP 子进程识别为前台进程。
  local process = pane:get_foreground_process_info()
  while process do
    if process.name:lower() == "codex.exe" then
      return true
    end
    if process.ppid == wezterm.procinfo.pid() or process.ppid == 0 then
      break
    end
    process = wezterm.procinfo.get_info_for_pid(process.ppid)
  end
  return false
end

local function codex_key(sequence, fallback)
  return wezterm.action_callback(function(window, pane)
    local action = in_codex(pane) and act.SendString(sequence) or fallback
    window:perform_action(action, pane)
  end)
end

local paste = act.PasteFrom("Clipboard")
if is_windows then
  paste = codex_key("\x16", paste)
elseif is_macos then
  paste = wezterm.action_callback(function(window, pane)
    local action = act.PasteFrom("Clipboard")
    if in_codex(pane) then
      -- macOS 上 Codex 用 Ctrl+V 读取图片，文本仍由终端粘贴。
      local ok, kind, err = wezterm.run_child_process({
        "/usr/bin/osascript", "-l", "JavaScript", "-e", [[
          ObjC.import("AppKit")
          $.NSPasteboard.generalPasteboard.availableTypeFromArray($.NSImage.imageTypes).js ? "image" : "text"
        ]],
      })
      if not ok then
        wezterm.log_error(err)
      elseif kind:match("^image") then
        action = act.SendString("\x16")
      end
    end
    window:perform_action(action, pane)
  end)
end

config.keys = {
  -- Clipboard
  {
    key = "c",
    mods = "CTRL|SHIFT",
    action = act.CopyTo("Clipboard"),
  },
  {
    key = "v",
    mods = "CTRL|SHIFT",
    action = paste,
  },

  -- Tabs and windows
  {
    key = "t",
    mods = "CTRL|SHIFT",
    action = act.SpawnTab("CurrentPaneDomain"),
  },
  {
    key = "n",
    mods = "CTRL|SHIFT",
    action = act.SpawnWindow,
  },
  {
    key = "w",
    mods = "CTRL|SHIFT",
    action = act.CloseCurrentPane({ confirm = true }),
  },
  {
    key = "Tab",
    mods = "CTRL",
    action = act.ActivateTabRelative(1),
  },
  {
    key = "Tab",
    mods = "CTRL|SHIFT",
    action = act.ActivateTabRelative(-1),
  },
  {
    key = "PageUp",
    mods = "CTRL|SHIFT",
    action = act.MoveTabRelative(-1),
  },
  {
    key = "PageDown",
    mods = "CTRL|SHIFT",
    action = act.MoveTabRelative(1),
  },
  -- Splits
  -- Ctrl+Shift+\ : split left/right
  {
    key = "|",
    mods = "CTRL|SHIFT",
    action = act.SplitPane({
      direction = "Right",
      size = { Percent = 50 },
    }),
  },

  -- Ctrl+Shift+- : split top/bottom
  {
    key = "_",
    mods = "CTRL|SHIFT",
    action = act.SplitPane({
      direction = "Down",
      size = { Percent = 50 },
    }),
  },

  -- Pane navigation: Ctrl+Shift+H/J/K/L
  {
    key = "h",
    mods = "CTRL|SHIFT",
    action = act.ActivatePaneDirection("Left"),
  },
  {
    key = "j",
    mods = "CTRL|SHIFT",
    action = act.ActivatePaneDirection("Down"),
  },
  {
    key = "k",
    mods = "CTRL|SHIFT",
    action = act.ActivatePaneDirection("Up"),
  },
  {
    key = "l",
    mods = "CTRL|SHIFT",
    action = act.ActivatePaneDirection("Right"),
  },

  -- Resize panes: Ctrl+Alt+Shift+H/J/K/L
  {
    key = "h",
    mods = "CTRL|ALT|SHIFT",
    action = act.AdjustPaneSize({ "Left", 3 }),
  },
  {
    key = "j",
    mods = "CTRL|ALT|SHIFT",
    action = act.AdjustPaneSize({ "Down", 3 }),
  },
  {
    key = "k",
    mods = "CTRL|ALT|SHIFT",
    action = act.AdjustPaneSize({ "Up", 3 }),
  },
  {
    key = "l",
    mods = "CTRL|ALT|SHIFT",
    action = act.AdjustPaneSize({ "Right", 3 }),
  },

  {
    key = "z",
    mods = "CTRL|SHIFT",
    action = act.TogglePaneZoomState,
  },

  -- Search and terminal tools
  {
    key = "o",
    mods = "CTRL|SHIFT",
    action = act.ShowLauncherArgs({ flags = "FUZZY|TABS" }),
  },
  {
    key = "d",
    mods = "CTRL|SHIFT",
    action = act.ShowDebugOverlay,
  },
  {
    key = "f",
    mods = "CTRL|SHIFT",
    action = act.Search("CurrentSelectionOrEmptyString"),
  },
  {
    key = "p",
    mods = "CTRL|SHIFT",
    action = act.ActivateCommandPalette,
  },
  {
    key = "x",
    mods = "CTRL|SHIFT",
    action = act.ActivateCopyMode,
  },
  {
    key = "Space",
    mods = "CTRL|SHIFT",
    action = act.QuickSelect,
  },

  -- Font size
  {
    key = "=",
    mods = "CTRL",
    action = act.IncreaseFontSize,
  },
  {
    key = "-",
    mods = "CTRL",
    action = act.DecreaseFontSize,
  },
  {
    key = "0",
    mods = "CTRL",
    action = act.ResetFontSize,
  },
}

if is_windows then
  -- 用 Win32 按下和释放事件向 Codex 传递 Ctrl+J，避免普通 LF 被忽略。
  local ctrl_j = "\x1b[74;36;10;1;8;1_\x1b[74;36;10;0;8;1_"
  table.insert(config.keys, {
    key = "j",
    mods = "CTRL",
    action = codex_key(ctrl_j, act.SendKey({ key = "j", mods = "CTRL" })),
  })
elseif is_macos then
  table.insert(config.keys, { key = "v", mods = "CMD", action = paste })
  table.insert(config.keys, {
    key = "Enter",
    mods = "SHIFT",
    action = codex_key("\n", act.SendKey({ key = "Enter", mods = "SHIFT" })),
  })
end

return config
