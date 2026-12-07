-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- TEMPORARY local override for https://github.com/omacom/omarchy/issues/19564
-- (same fix as omarchy PR #19641; see also #16328). Omarchy's per-monitor
-- workspaces count Hyprland's FALLBACK output as a real monitor: when the only
-- display drops out for a moment, FALLBACK is given a workspace block, all
-- workspaces get renumbered into it, and when the display returns (parked on a
-- fresh empty workspace 1) they are restored to the NEXT free slots instead of
-- their own -- workspace 1 ends up empty and everything shifts up by one.
-- This shadows default.hypr.monitor-workspaces with the same upstream file,
-- patched to skip FALLBACK in connected(). It reads the upstream source at
-- load time, so other upstream changes keep applying, and it becomes a no-op
-- passthrough once omarchy ships #19641. DELETE THIS BLOCK after an omarchy
-- update that includes PR #19641.
package.preload["default.hypr.monitor-workspaces"] = function()
  local path = (os.getenv("OMARCHY_PATH") or "/usr/share/omarchy")
    .. "/default/hypr/monitor-workspaces.lua"
  local file = assert(io.open(path, "r"))
  local src = file:read("*a")
  file:close()

  local needle = "if not monitor.is_mirror and monitor.name ~= gone then"
  local patched = "if not monitor.is_mirror and monitor.name ~= gone "
    .. 'and monitor.name ~= "FALLBACK" then'
  local at = src:find(needle, 1, true)
  if at then
    src = src:sub(1, at - 1) .. patched .. src:sub(at + #needle)
  end

  return assert(load(src, "@" .. path))()
end

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })
hl.config({
  xwayland = {
    force_zero_scaling = true,
  },

  input = {
    kb_layout = "us,us",
    kb_variant = ",intl",
  },
})

-- Battle.net's login window (title "Battle.net Login") isn't matched by
-- Omarchy's stock battlenet rules, so it spawns unmanaged and lands off-screen.
-- Float it centered on the active workspace instead.
o.window({ class = "^steam_app_battlenet$", title = "^Battle\\.net Login$" }, {
  float = true,
  center = true,
})
