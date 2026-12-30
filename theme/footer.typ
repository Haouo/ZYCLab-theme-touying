#import "@preview/touying:0.8.1": components, utils
#import "design.typ": footer-descent, size, spacing-md

#let _source-cell(source, footer-height, descent) = layout(area => {
  let wrap(body) = {
    // Long unbroken ASCII runs (e.g. DOI suffixes) can overhang a Typst
    // paragraph even when it reports the requested width. Keep the link
    // wrapper and add soft break opportunities only to oversized runs.
    show regex("[!-~]{8,}"): token => context {
      if std.measure(token).width <= area.width {
        token
      } else {
        token.text.clusters().chunks(8).map(chunk => chunk.join()).join("\u{200b}")
      }
    }
    body
  }
  let source = wrap(source)
  // Keep a one-line footer at its existing position. A wrapped source can
  // use the gap above the footer, while leaving a gap to the body and frame.
  let usable-height = footer-height - spacing-md - 2pt
  if std.measure(width: area.width, source).height <= usable-height {
    return source
  }
  let source = {
    set par(leading: 0.28em)
    source
  }
  let source-height = std.measure(width: area.width, source).height
  let max-lift = calc.max(0pt, descent - 2pt)
  let lift = calc.max(0pt, source-height - usable-height)
  assert(
    lift <= max-lift,
    message: "Footer source does not fit ("
      + repr(source-height)
      + " needed, "
      + repr(usable-height + max-lift)
      + " available). Use a shorter linked label, move details to the references, or increase the bottom page margin with config-page.",
  )
  move(dy: -lift, source)
})

#let slide-footer(source, self) = context {
  let colors = self.store.lab
  set text(font: self.store.fonts, size: size.foot, fill: colors.muted)
  let page-number = if self.store.numbers {
    [#utils.slide-counter.display() / #utils.last-slide-number]
  }
  let descent = self.page.at("footer-descent", default: footer-descent)
  let descent = if type(descent) == length { descent } else { 0pt }
  layout(area => grid(
    columns: (1fr, auto),
    column-gutter: spacing-md,
    align: if source == none { horizon } else { top },
    if source != none {
      _source-cell(source, area.height, descent)
    } else if self.store.progress {
      components.progress-bar(colors.accent, colors.muted.transparentize(80%))
    },
    page-number,
  ))
}
