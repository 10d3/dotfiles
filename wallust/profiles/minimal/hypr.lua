-- Minimal profile: sharp corners, no blur, tight gaps.
hl.config({
  general = {
    gaps_in  = 3,
    gaps_out = 6,
  },
  decoration = {
    rounding = 4,
    blur = {
      enabled = false,
    },
  },
})
