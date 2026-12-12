-- macOS profile: softly rounded, frosted glass.
hl.config({
  general = {
    gaps_in  = 5,
    gaps_out = 12,
  },
  decoration = {
    rounding = 16,
    blur = {
      enabled  = true,
      size     = 10,
      passes   = 3,
      vibrancy = 0.25,
    },
  },
})
