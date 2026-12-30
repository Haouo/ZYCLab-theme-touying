#import "design.typ": palette, spacing-lg, spacing-md, spacing-xs

// Touying confines the page background to the slide half in second-screen
// mode. Use a sized box and a top-left origin within that background region.
#let lab-frame(dark: false, panel: true) = {
  let colors = palette(dark)
  box(width: 100%, height: 100%, align(top + left, layout(area => {
    let (width, height) = (area.width, area.height)
    let side-band = spacing-lg
    let top-band = spacing-md
    let cut-top = width * 0.435
    let cut-bottom = width * 0.62
    let band(cut-start, cut-end, y, thickness) = {
      place(top + left, dy: y, polygon(
        fill: colors.mint,
        (0pt, 0pt),
        (cut-start, 0pt),
        (cut-end, thickness),
        (0pt, thickness),
      ))
      place(top + left, dx: cut-start, dy: y, polygon(
        fill: colors.peach,
        (0pt, 0pt),
        (width - cut-start, 0pt),
        (width - cut-start, thickness),
        (cut-end - cut-start, thickness),
      ))
    }

    if panel {
      // The top and bottom bands follow the same diagonal as the full cover.
      let offset = (cut-bottom - cut-top) * (top-band / height)
      band(cut-top, cut-top + offset, 0pt, top-band)
      band(cut-bottom - offset, cut-bottom, height - top-band, top-band)
      for (side, fill) in ((left, colors.mint), (right, colors.peach)) {
        place(side + top, dy: top-band, rect(
          width: side-band,
          height: height - 2 * top-band,
          fill: fill,
        ))
      }
    } else {
      band(cut-top, cut-bottom, 0pt, height)
    }

    let inset = spacing-xs
    place(center + top, dy: inset, rect(
      width: width - 2 * inset,
      height: height - 2 * inset,
      stroke: 0.5pt + colors.frame-line,
    ))
    for side in (left, right) {
      place(
        side + top,
        dy: (height - side-band) / 2,
        dx: if side == left { inset } else { -inset },
        box(width: side-band / 2, height: side-band, clip: true, align(side, circle(
          radius: side-band / 2,
          fill: colors.frame-line,
        ))),
      )
    }
  })))
}
