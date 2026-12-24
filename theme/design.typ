// Type scale and spacing adapted from Calmly-Touying (see LICENSE.calmly).
#let golden = (1 + calc.sqrt(5)) / 2
#let spacing-xs = 6pt
#let spacing-md = 16pt
#let spacing-lg = 24pt
#let margin = 48pt
#let size = (display: 42pt, title: 34pt, heading: 26pt, body: 17pt,
  small: 15pt, caption: 13pt, foot: 11pt)
#let palette(dark) = if dark {
  (paper: rgb("#172522"), ink: rgb("#F3F8F6"), muted: rgb("#BBCDC9"),
   accent: rgb("#8DC0B1"), warm: rgb("#F3C6A5"), alert: rgb("#FFADA6"))
} else {
  (paper: white, ink: rgb("#172523"), muted: rgb("#495D59"),
   accent: rgb("#21665A"), warm: rgb("#914C26"), alert: rgb("#AC2823"))
}

#let styles(self: none, body) = {
  let c = self.store.lab
  set text(font: self.store.fonts, size: size.body, fill: c.ink)
  set par(leading: 0.7em, justify: false)
  set list(marker: text(fill: c.accent)[•], indent: spacing-md)
  show link: set text(fill: c.accent)
  show strong: set text(weight: "semibold")
  show raw: set text(size: size.caption)
  show math.equation.where(block: true): set text(size: 1.15em)
  show footnote.entry: set text(size: size.foot)
  body
}
