#import "design.typ": callout-colors, size, spacing-md, spacing-xs

/// Place a full-width callout in the current flow.
/// - body (content): Callout contents, including Touying reveals in a slide.
/// - title (none, content): Optional label above the contents.
/// - color (auto, color): Accent for the rule and background tint.
/// -> content
#let callout(body, title: none, color: auto) = {
  let accent = if color == auto { callout-colors.finding } else { color }
  block(
    width: 100%,
    inset: spacing-md,
    stroke: (left: 3pt + accent),
    fill: accent.transparentize(91%),
    radius: (right: spacing-xs),
  )[
    #if title != none {
      text(weight: "semibold", title)
      v(spacing-xs)
    }
    #body
  ]
}

/// Mark a finding with a mint-accented callout.
/// - body (content): The finding and supporting information.
/// - title (none, content): Label shown above the finding.
/// - color (auto, color): Accent for the rule and background tint.
/// -> content
#let finding(body, title: [Finding], color: auto) = callout(body, title: title, color: color)

/// Mark a question with a blue-accented callout.
/// - body (content): The question or prompt.
/// - title (none, content): Label shown above the question.
/// - color (auto, color): Accent for the rule and background tint.
/// -> content
#let question(body, title: [Question], color: callout-colors.question) = callout(
  body,
  title: title,
  color: color,
)

/// Mark a limitation with a warm-accented callout.
/// - body (content): The limitation and its context.
/// - title (none, content): Label shown above the limitation.
/// - color (auto, color): Accent for the rule and background tint.
/// -> content
#let limitation(body, title: [Limitation], color: callout-colors.limitation) = callout(
  body,
  title: title,
  color: color,
)

#let panel-caption(tag, caption) = {
  if tag == none and caption == none { return none }
  align(center, text(size.caption, [
    #if tag != none { text(weight: "semibold", tag) }
    #if tag != none and caption != none { h(0.4em) }
    #caption
  ]))
}

// A bounded panel measures the caption at its final width, then scales only
// the graphic. Keep an explicit canvas width so relative-sized elements
// resolve before scaling; fixed-size visuals can use a wider canvas.
#let fit-panel(body, caption) = layout(area => {
  let caption-height = if caption == none {
    0pt
  } else {
    measure(width: area.width, caption).height + spacing-xs
  }
  let graphic-height = area.height - caption-height
  assert(
    graphic-height > 0pt,
    message: "Panel caption needs "
      + repr(caption-height)
      + " of the available "
      + repr(area.height)
      + ". Increase the panel height, shorten the caption, or use a separate slide.",
  )

  let canvas-width = calc.max(area.width, measure(body).width)
  let graphic = box(width: canvas-width, align(center, body))
  let height = measure(graphic).height
  let ratio = calc.min(100%, area.width / canvas-width * 100%, if height == 0pt {
    100%
  } else {
    graphic-height / height * 100%
  })
  let visual = align(center, scale(x: ratio, y: ratio, reflow: true, graphic))
  block(width: area.width, above: 0pt, below: 0pt, stack(
    spacing: spacing-xs,
    visual,
    ..if caption == none { () } else { (caption,) },
  ))
})

/// Center a visual and its optional caption.
/// - body (content): An image, plot, or other visual content.
/// - tag (none, content): Optional panel label such as `[A]`.
/// - caption (none, content): Caption placed below the visual.
/// - height (auto, length): Total panel height. A positive length contains the
///   graphic at its original aspect ratio and reserves space for the caption.
///   Use `auto` for content that needs native flow or nested reveals.
/// -> content
#let panel(body, tag: none, caption: none, height: auto) = {
  let caption = panel-caption(tag, caption)
  if height != auto {
    assert(
      type(height) == length and height > 0pt,
      message: "Panel height must be auto or a positive length.",
    )
    return block(width: 100%, height: height, align(horizon, fit-panel(body, caption)))
  }
  block(width: 100%)[
    #align(center, body)
    #if caption != none {
      v(spacing-xs)
      caption
    }
  ]
}

/// Lay out panels (or ordinary Typst content) in a grid.
/// - items (arguments): Panels in reading order.
/// - columns (int, array): Equal-width column count or Typst grid column tracks.
/// - gutter (length, relative, array): Gap between cells, as in Typst grids.
/// -> content
#let panels(..items, columns: 2, gutter: spacing-md) = {
  if type(columns) == int {
    assert(columns > 0, message: "Panels need at least one column.")
    columns = (1fr,) * columns
  }
  grid(columns: columns, gutter: gutter, ..items.pos())
}

/// Render a definition grid from (term, description) pairs.
/// - pairs (arguments): Positional two-item arrays, for example `($n$, [Sample size])`.
/// -> content
#let definitions(..pairs) = {
  let cells = pairs
    .pos()
    .enumerate()
    .map(((index, pair)) => {
      assert(
        type(pair) == array and pair.len() == 2,
        message: "Definition " + str(index + 1) + " must be a (term, description) pair.",
      )
      pair
    })
    .flatten()
  set text(size.small)
  grid(columns: (auto, 1fr), gutter: spacing-md, ..cells)
}
