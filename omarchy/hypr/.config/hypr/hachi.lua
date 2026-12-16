-- Personal Hyprland settings, loaded last by one line in ~/.config/hypr/hyprland.lua
-- (Omarchy keeps owning input.lua and the rest).

-- Discord: open the main window on the workspace where its updater appeared, not on
-- whatever workspace is active when the update finishes. The first Discord window of
-- a launch (the updater) records its workspace; the next one (the main window, within
-- two minutes) is moved there without switching you away.
local discord_launch = nil -- { workspace = id, at = os.time() }

local function is_discord(window)
  return window and (window.class or ""):lower() == "discord"
end

hl.on("window.open", function(window)
  if not is_discord(window) or not window.workspace then
    return
  end

  if discord_launch and os.time() - discord_launch.at <= 120 then
    local target = discord_launch.workspace
    discord_launch = nil
    if window.workspace.id ~= target then
      hl.dispatch(hl.dsp.window.move({ workspace = tostring(target), follow = false, window = "address:" .. window.address }))
    end
    return
  end

  -- Only start tracking when this is Discord's only window (a fresh launch).
  for _, other in ipairs(hl.get_windows()) do
    if is_discord(other) and other.address ~= window.address then
      return
    end
  end
  discord_launch = { workspace = window.workspace.id, at = os.time() }
end)

-- かな (JIS Katakana/Hiragana key, keycode 101) switches English / Thai. The layouts
-- come from omarchy-setup-keyboard; Left Alt + Right Alt keeps working too.
o.bind("code:101", "Switch keyboard layout (English / Thai)", "hyprctl switchxkblayout all next")

-- Natural (inverse) touchpad scrolling.
hl.config({
  input = {
    touchpad = {
      natural_scroll = true,
    },
  },
})
