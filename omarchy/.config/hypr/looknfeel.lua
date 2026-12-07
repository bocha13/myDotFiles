-- Change the default Omarchy look'n'feel.

-- DOCS:
-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
hl.config({
  general = {
    gaps_in = 0,
    gaps_out = 0,
    col = {
      -- active_border = "rgb(ff5555)", -- focused split
      active_border = "#ebdbb2", -- focused split
    },
  },
  decoration = {
    dim_inactive = false,
    dim_strength = 0.0,
  },
  -- Omarchy's default is 0.49, which leaves a 2% sliver of empty space on
  -- the left and right of a scrolling-layout workspace (it's there to make
  -- room for Omarchy's default gaps, which are 0 here). With 0.5, columns
  -- fill the screen edge to edge.
  scrolling = {
    column_width = 0.5,
  }
})

-- Keep windows fully opaque whether focused or not.
o.window({ tag = "default-opacity" }, { opacity = "1 1" })

-- Brave removes the default-opacity tag, so override its browser tag separately.
o.window({ tag = "chromium-based-browser" }, { opacity = "1 1" })

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
