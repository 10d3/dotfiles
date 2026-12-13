-- Extra macOS polish layered over shape.json (soft elevation shadow).
-- Core gaps, squircle rounding_power=4.0, and blur come from mac/shape.json.
hl.config({
  decoration = {
    shadow = {
      enabled      = true,
      range        = 16,
      render_power = 3,
      offset       = { 0, 4 },
      color        = "rgba(0, 0, 0, 0.28)",
    },
  },
})
