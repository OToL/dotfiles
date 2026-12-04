---@diagnostic disable: unused-local

-- Pull in the wezterm API
local wezterm = require 'wezterm'
local act = wezterm.action

-- This will hold the configuration.
local config = wezterm.config_builder()

----------------------------------------------------------
--                    CORE                               -
----------------------------------------------------------

config.font_size = 10
-- same face as Windows Terminal (WezTerm otherwise uses its bundled JetBrains Mono)
-- Medium: FreeType draws thinner stems than WT's DirectWrite (which boosts text contrast),
-- so at Regular the glyphs rarely reach their full colour and look washed out
config.font = wezterm.font('JetBrainsMono Nerd Font Mono', { weight = 'Medium' })
-- Match Windows Terminal: its default antialiasingMode is grayscale, not ClearType.
-- HorizontalLcd gave colour fringes on every stem, which read as blur.
config.freetype_load_target = 'Normal'
config.freetype_render_target = 'Normal'
-- WT packs a 10pt cell into 16px rows, WezTerm into 17px
config.line_height = 0.94
config.window_decorations = "RESIZE"
config.color_scheme = 'Catppuccin Mocha'

----------------------------------------------------------
--                  PERFORMANCE                          -
----------------------------------------------------------

local function on_battery()
  for _, b in ipairs(wezterm.battery_info()) do
    if b.state == 'Discharging' then return true end
  end
  return false -- no battery (desktop), charging, or full
end

-- Evaluated once at load; reload config (Ctrl+Shift+R) after plugging/unplugging
local power_mode = on_battery() and 'battery' or 'plugged'

-- Frame pacing
config.cursor_blink_rate = 0  -- no blink = fewer redraws

-- Renderer: "OpenGL" | "WebGpu" | "Software"
if power_mode == 'battery' then
  -- WebGpu lets the low-power (integrated) adapter be picked
  config.front_end = "WebGpu"
  config.webgpu_power_preference = "LowPower"
  config.max_fps = 75         -- fewer frames when busy
  config.animation_fps = 1    -- disables easing animations
else
  -- OpenGL: lower input-to-screen latency than WebGpu on Windows; it renders on the GPU driving the
  -- display, so no discrete-to-integrated frame copy on hybrid laptops
  config.front_end = "OpenGL"
  config.max_fps = 144        -- default 60; match your monitor
  config.animation_fps = 60
end

-- Throughput
config.scrollback_lines = 10000

----------------------------------------------------------
--                  TABS & STATUS BAR                    -
----------------------------------------------------------

config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = true
config.tab_max_width = 32

wezterm.on('update-right-status', function(window, _pane)
  local workspace = window:active_workspace()
  local datetime = wezterm.strftime('%Y-%m-%d %H:%M')

  local mode_icon, mode_color
  if power_mode == 'battery' then
    mode_icon, mode_color = wezterm.nerdfonts.md_battery, 'Olive'
  else
    mode_icon, mode_color = wezterm.nerdfonts.md_power_plug, 'Lime'
  end

  window:set_right_status(wezterm.format({
    { Foreground = { AnsiColor = mode_color } }, { Text = ' ' .. mode_icon .. ' ' .. power_mode .. ' ' },
    { Foreground = { AnsiColor = 'Grey' } },     { Text = '│' },
    { Foreground = { AnsiColor = 'Fuchsia' } },  { Text = ' ' .. wezterm.nerdfonts.md_briefcase .. ' ' .. workspace .. ' ' },
    { Foreground = { AnsiColor = 'Grey' } },     { Text = '│' },
    { Foreground = { AnsiColor = 'Aqua' } },     { Text = ' ' .. wezterm.nerdfonts.md_clock_outline .. ' ' .. datetime .. ' ' },
  }))
end)

----------------------------------------------------------
--                       PLUGINS                         -
----------------------------------------------------------

local sessions = wezterm.plugin.require( "https://github.com/abidibo/wezterm-sessions")
local smart_splits = wezterm.plugin.require('https://github.com/mrjones2014/smart-splits.nvim')

----------------------------------------------------------
--                  WORKSPACE MANAGER                    -
----------------------------------------------------------

local WEZTERM_EXE = wezterm.executable_dir .. '/' .. (wezterm.target_triple:find('windows') and 'wezterm.exe' or 'wezterm')

local pending_workspace_action = nil
local open_workspace_manager  -- forward decl; assigned below

local function kill_workspace(name)
  for _, win in ipairs(wezterm.mux.all_windows()) do
    if win:get_workspace() == name then
      for _, tab in ipairs(win:tabs()) do
        for _, pane in ipairs(tab:panes()) do
          wezterm.run_child_process {
            WEZTERM_EXE, 'cli', 'kill-pane',
            '--pane-id', tostring(pane:pane_id()),
          }
        end
      end
    end
  end
end

local function prompt_rename_workspace(window, pane, name)
  window:perform_action(
    act.PromptInputLine {
      description = wezterm.format {
        { Attribute = { Intensity = 'Bold' } },
        { Foreground = { AnsiColor = 'Fuchsia' } },
        { Text = "Rename workspace '" .. name .. "' to: " },
      },
      action = wezterm.action_callback(function(win, p, line)
        if line and line ~= '' and line ~= name then
          wezterm.mux.rename_workspace(name, line)
        end
        win:perform_action(open_workspace_manager, p)
      end),
    },
    pane
  )
end

local function prompt_delete_workspace(window, pane, name)
  window:perform_action(
    act.PromptInputLine {
      description = wezterm.format {
        { Attribute = { Intensity = 'Bold' } },
        { Foreground = { AnsiColor = 'Red' } },
        { Text = "Delete workspace '" .. name .. "'? (y/N): " },
      },
      action = wezterm.action_callback(function(win, p, line)
        if line and (line:lower() == 'y' or line:lower() == 'yes') then
          kill_workspace(name)
        end
        win:perform_action(open_workspace_manager, p)
      end),
    },
    pane
  )
end

local function prompt_create_workspace(window, pane)
  window:perform_action(
    act.PromptInputLine {
      description = wezterm.format {
        { Attribute = { Intensity = 'Bold' } },
        { Foreground = { AnsiColor = 'Fuchsia' } },
        { Text = 'New workspace name: ' },
      },
      action = wezterm.action_callback(function(win, p, line)
        if line and line ~= '' then
          -- creates the workspace if it doesn't exist, switches to it otherwise
          win:perform_action(act.SwitchToWorkspace { name = line }, p)
        else
          win:perform_action(open_workspace_manager, p)
        end
      end),
    },
    pane
  )
end

local kill_other_panes = wezterm.action_callback(function(window, pane)
  local cur_id = pane:pane_id()
  for _, p in ipairs(window:active_tab():panes()) do
    if p:pane_id() ~= cur_id then
      wezterm.run_child_process {
        WEZTERM_EXE, 'cli', 'kill-pane', '--pane-id', tostring(p:pane_id()),
      }
    end
  end
end)

open_workspace_manager = wezterm.action_callback(function(window, pane)
  local active = window:active_workspace()
  local choices = {}
  for _, name in ipairs(wezterm.mux.get_workspace_names()) do
    local label = name
    if name == active then
      label = wezterm.format {
        { Foreground = { AnsiColor = 'Green' } },
        { Text = name .. '  (current)' },
      }
    end
    table.insert(choices, { id = name, label = label })
  end

  pending_workspace_action = nil

  window:perform_action(
    act.ActivateKeyTable { name = 'workspace_manager', one_shot = false },
    pane
  )

  window:perform_action(
    act.InputSelector {
      title = 'Workspaces',
      fuzzy = true,
      description = 'Enter: switch  │  Ctrl+N: new  │  Ctrl+R: rename  │  Ctrl+C: delete  │  Esc: cancel',
      -- shown instead of description while fuzzy matching is active
      fuzzy_description = 'Enter: switch  │  Ctrl+N: new  │  Ctrl+R: rename  │  Ctrl+C: delete  │  Esc: cancel  │  Filter: ',
      choices = choices,
      action = wezterm.action_callback(function(win, p, id, _label)
        win:perform_action(act.PopKeyTable, p)
        -- before the id check: creating doesn't need a selected entry
        if pending_workspace_action == 'create' then
          pending_workspace_action = nil
          prompt_create_workspace(win, p)
          return
        end
        if not id then
          pending_workspace_action = nil
          return
        end
        local action = pending_workspace_action or 'switch'
        pending_workspace_action = nil

        if action == 'switch' then
          win:perform_action(act.SwitchToWorkspace { name = id }, p)
        elseif action == 'rename' then
          prompt_rename_workspace(win, p, id)
        elseif action == 'delete' then
          if id == win:active_workspace() then
            return  -- refuse to delete the active workspace
          end
          prompt_delete_workspace(win, p, id)
        end
      end),
    },
    pane
  )
end)

config.key_tables = {
  workspace_manager = {
    { key = 'n', mods = 'CTRL', action = wezterm.action_callback(function(win, pane)
      pending_workspace_action = 'create'
      win:perform_action(act.PopKeyTable, pane)
      win:perform_action(act.SendKey { key = 'Enter' }, pane)
    end) },
    { key = 'c', mods = 'CTRL', action = wezterm.action_callback(function(win, pane)
      pending_workspace_action = 'delete'
      win:perform_action(act.PopKeyTable, pane)
      win:perform_action(act.SendKey { key = 'Enter' }, pane)
    end) },
    { key = 'r', mods = 'CTRL', action = wezterm.action_callback(function(win, pane)
      pending_workspace_action = 'rename'
      win:perform_action(act.PopKeyTable, pane)
      win:perform_action(act.SendKey { key = 'Enter' }, pane)
    end) },
  },
}

----------------------------------------------------------
--                   KEY BINDINGS                        -
----------------------------------------------------------

-- Smart resize: Right/Up grow the pane; Left/Down shrink it.
-- Growing expands the current pane (falls back to opposite edge if needed).
-- Shrinking expands the neighbor toward us, which reduces our size.
local function smart_resize(dir)
  return wezterm.action_callback(function(window, pane)
    local panes = window:active_tab():panes_with_info()
    local cur_id = pane:pane_id()
    local cur
    for _, p in ipairs(panes) do
      if p.pane:pane_id() == cur_id then cur = p; break end
    end
    if not cur then return end

    local right_pane, left_pane, bottom_pane, top_pane
    for _, p in ipairs(panes) do
      if p.pane:pane_id() ~= cur_id then
        if p.left >= cur.left + cur.width  and not right_pane  then right_pane  = p.pane end
        if p.left + p.width <= cur.left    and not left_pane   then left_pane   = p.pane end
        if p.top  >= cur.top  + cur.height and not bottom_pane then bottom_pane = p.pane end
        if p.top  + p.height <= cur.top    and not top_pane    then top_pane    = p.pane end
      end
    end

    if dir == 'Right' then      -- wider: expand current pane rightward, fallback leftward
      local d = right_pane and 'Right' or 'Left'
      window:perform_action(act.AdjustPaneSize { d, 5 }, pane)
    elseif dir == 'Left' then   -- narrower: expand neighbor toward us
      local neighbor = right_pane or left_pane
      local d        = right_pane and 'Left' or 'Right'
      if neighbor then window:perform_action(act.AdjustPaneSize { d, 5 }, neighbor) end
    elseif dir == 'Up' then     -- taller: expand current pane upward, fallback downward
      local d = top_pane and 'Up' or 'Down'
      window:perform_action(act.AdjustPaneSize { d, 5 }, pane)
    elseif dir == 'Down' then   -- shorter: expand neighbor toward us
      local neighbor = bottom_pane or top_pane
      local d        = bottom_pane and 'Up' or 'Down'
      if neighbor then window:perform_action(act.AdjustPaneSize { d, 5 }, neighbor) end
    end
  end)
end

-- Yazi toggle: one yazi tab per window (so per workspace).
-- From any tab: go to the yazi tab, spawning it if needed. From the yazi tab: back to the previous tab.
local YAZI_TITLE = 'yazi'
local toggle_yazi = wezterm.action_callback(function(window, pane)
  local mux_win = window:mux_window()

  if mux_win:active_tab():get_title() == YAZI_TITLE then
    window:perform_action(act.ActivateLastTab, pane)
    return
  end

  for _, tab in ipairs(mux_win:tabs()) do
    if tab:get_title() == YAZI_TITLE then
      tab:activate()
      return
    end
  end

  -- macOS/Linux: run through a login shell, GUI-launched WezTerm doesn't get the user PATH (e.g. Homebrew)
  local yazi_args = wezterm.target_triple:find('windows')
      and { 'yazi' }
      or { os.getenv('SHELL') or '/bin/sh', '-lc', 'yazi' }
  local tab = mux_win:spawn_tab { args = yazi_args }
  tab:set_title(YAZI_TITLE)
end)

config.leader = { key = 'Space', mods = 'CTRL', timeout_milliseconds = 1000 }

config.keys = {
    -- base
    { key = 'w', mods = 'CTRL|SHIFT', action = open_workspace_manager },
    { key = 'o', mods = 'CTRL|SHIFT', action = kill_other_panes },
    { key = 'y', mods = 'CTRL|SHIFT', action = toggle_yazi },
    { key = 'h', mods = 'CTRL|SHIFT', action = act.ActivatePaneDirection 'Left' },
    { key = 'j', mods = 'CTRL|SHIFT', action = act.ActivatePaneDirection 'Down' },
    { key = 'k', mods = 'CTRL|SHIFT', action = act.ActivatePaneDirection 'Up' },
    { key = 'l', mods = 'CTRL|SHIFT', action = act.ActivatePaneDirection 'Right' },
    { key = 'LeftArrow',  mods = 'CTRL|SHIFT', action = smart_resize('Left') },
    { key = 'RightArrow', mods = 'CTRL|SHIFT', action = smart_resize('Right') },
    { key = 'UpArrow',    mods = 'CTRL|SHIFT', action = smart_resize('Up') },
    { key = 'DownArrow',  mods = 'CTRL|SHIFT', action = smart_resize('Down') },
}

-- Windows: ConPTY has no encoding for CTRL+, and delivers it as ^L, so send CTRL+F12 instead
-- (nvim maps both to the Claude Code toggle)
if wezterm.target_triple:find('windows') then
  table.insert(config.keys, { key = ',', mods = 'CTRL', action = act.SendKey { key = 'F12', mods = 'CTRL' } })
end

for i = 1, 9 do
  table.insert(config.keys, {
    key = tostring(i),
    mods = 'ALT',
    action = act.ActivateTab(i - 1),
  })
end

-- must come after config.keys is defined; apply_to_config appends into it
smart_splits.apply_to_config(config, {
  direction_keys = {
    move = { 'h', 'j', 'k', 'l' },
  },
  modifiers = {
    move = 'CTRL',
  },
  log_level = 'info',
})

-- Run `ya pkg <subcmd>` in a new tab, kept open until Enter so the output can be read.
-- macOS/Linux go through a login shell for the same PATH reason as toggle_yazi.
local function ya_pkg(subcmd)
  local cmd = 'ya pkg ' .. subcmd
  local args = wezterm.target_triple:find('windows')
      and { 'cmd.exe', '/c', cmd .. ' & pause' }
      or { os.getenv('SHELL') or '/bin/sh', '-lc', cmd .. '; printf "\\nPress Enter to close"; read -r _' }
  return act.SpawnCommandInNewTab { args = args }
end

----------------------------------------------------------
--                  COMMAND PALETTE                      -
----------------------------------------------------------

wezterm.on('augment-command-palette', function(_, _)
  return {
    {
      brief = 'Save session',
      icon = 'md_content_save',
      action = wezterm.action_callback(function(window, _)
        sessions.save_state(window, true)
      end),
    },
    {
      brief = 'Load session',
      icon = 'md_folder_open',
      action = wezterm.action_callback(function(window, pane)
        sessions.load_state(window, pane)
      end),
    },
    {
      brief = 'Restore session',
      icon = 'md_restore',
      action = wezterm.action_callback(function(window, _)
        sessions.restore_state(window)
      end),
    },
    {
      brief = 'Delete session',
      icon = 'md_delete',
      action = act.EmitEvent('delete_session'),
    },
    {
      brief = 'Rename current tab',
      icon = 'md_rename_box',
      action = act.PromptInputLine {
        description = wezterm.format {
          { Attribute = { Intensity = 'Bold' } },
          { Foreground = { AnsiColor = 'Fuchsia' } },
          { Text = 'Rename tab: ' },
        },
        action = wezterm.action_callback(function(window, _, line)
          if line then
            window:active_tab():set_title(line)
          end
        end),
      },
    },
    {
      brief = 'Rename current workspace',
      icon = 'md_briefcase_edit',
      action = act.PromptInputLine {
        description = wezterm.format {
          { Attribute = { Intensity = 'Bold' } },
          { Foreground = { AnsiColor = 'Fuchsia' } },
          { Text = 'Rename workspace: ' },
        },
        action = wezterm.action_callback(function(window, _, line)
          if line and line ~= '' then
            wezterm.mux.rename_workspace(window:active_workspace(), line)
          end
        end),
      },
    },
    {
      brief = 'Workspaces…',
      icon = 'md_briefcase_search',
      action = open_workspace_manager,
    },
    {
      brief = 'Yazi: install packages',
      icon = 'md_package_variant_closed',
      action = ya_pkg('install'),
    },
    {
      brief = 'Yazi: upgrade packages',
      icon = 'md_update',
      action = ya_pkg('upgrade'),
    },
  }
end)

return config
