#import "design.typ": size, spacing-xs, spacing-md, spacing-lg

// current text fill follows the active theme. Only the rule uses an accent.
#let callout(body, title: none, color: auto) = context {
  let accent = if color == auto { rgb("#509D8D") } else { color }
  block(width: 100%, inset: spacing-md, stroke: (left: 3pt + accent),
    fill: accent.transparentize(91%), radius: (right: spacing-xs))[
    #if title != none {
      strong(title)
      v(spacing-xs)
    }
    #body
  ]
}
#let finding = callout.with(title: [Finding])
#let question = callout.with(title: [Question], color: rgb("#6491C3"))
#let limitation = callout.with(title: [Limitation], color: rgb("#CE734F"))

// Paths should be resolved by image() at the call site. A panel is also
// happy to take a Typst plot or any other content of a known size.
#let panel(body, tag: none, caption: none) = block(width: 100%)[
  #align(center, body)
  #if caption != none or tag != none {
    v(spacing-xs)
    align(center, text(size.caption, [
      #if tag != none { strong(tag); h(0.4em) }
      #caption
    ]))
  }
]

#let panels(..items, columns: 2, gutter: spacing-md) = grid(
  columns: if type(columns) == int { (1fr,) * columns } else { columns },
  gutter: gutter, ..items.pos(),
)

#let definitions(..pairs) = {
  set text(size.small)
  grid(columns: (auto, 1fr), gutter: spacing-md,
    ..pairs.pos().map(pair => (pair.first(), pair.last())).flatten())
}
