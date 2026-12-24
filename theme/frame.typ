#import "design.typ": spacing-lg, spacing-xs, spacing-md

// Paint only the page margins. The page fill remains visible through the
// middle, including on focus and standout slides with their own fills.
#let lab-frame(dark: false, panel: true) = block(width: 100%, height: 100%, layout(size => {
  let (w, h) = (size.width, size.height)
  let mint = if dark { rgb("#28564E") } else { rgb("#8DC0B1") }
  let peach = if dark { rgb("#64483D") } else { rgb("#F3E0D2") }
  let ink = if dark { rgb("#CAD9D6") } else { white }
  let x = spacing-lg
  let y = spacing-md
  let a = w * 0.435
  let b = w * 0.62
  let strip = (p, q, t, b) => {
    place(horizon + left, dy: (t + b - h) / 2, polygon(fill: mint, (0pt, 0pt), (p, 0pt), (q, b - t), (0pt, b - t)))
    place(horizon + left, dx: p, dy: (t + b - h) / 2, polygon(fill: peach, (0pt, 0pt), (w - p, 0pt), (w - p, b - t), (q - p, b - t)))
  }
  if panel {
    let dx = (b - a) * (y / h)
    strip(a, a + dx, 0pt, y)
    strip(b - dx, b, h - y, h)
    for (side, fill) in ((left, mint), (right, peach)) {
      place(side + horizon, rect(width: x, height: h - 2 * y, fill: fill))
    }
  } else {
    strip(a, b, 0pt, h)
  }
  let inset = spacing-xs
  place(center + horizon, rect(width: w - 2 * inset, height: h - 2 * inset, stroke: 0.5pt + ink))
  for side in (left, right) {
    place(side + horizon, dx: if side == left { inset } else { -inset },
      box(width: x / 2, height: x, clip: true,
        align(side, circle(radius: x / 2, fill: ink))))
  }
}))
