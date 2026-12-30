// Type scale and spacing adapted from Calmly-Touying (see LICENSE.calmly).
#let golden = (1 + calc.sqrt(5)) / 2
#let spacing-xs = 6pt
#let spacing-md = 16pt
#let spacing-lg = 24pt
#let margin = 48pt
#let content-margin = (x: margin, top: 32pt, bottom: 40pt)
#let cover-margin = 64pt
#let footer-descent = 7pt
#let size = (
  display: 42pt,
  title: 34pt,
  heading: 26pt,
  body: 17pt,
  subtitle: 18pt,
  small: 15pt,
  caption: 13pt,
  foot: 11pt,
)
#let callout-colors = (
  finding: rgb("#509D8D"),
  question: rgb("#6491C3"),
  limitation: rgb("#CE734F"),
)
#let palette(dark) = if dark {
  (
    paper: rgb("#172522"),
    ink: rgb("#F3F8F6"),
    muted: rgb("#BBCDC9"),
    accent: rgb("#8DC0B1"),
    warm: rgb("#F3C6A5"),
    mint: rgb("#28564E"),
    peach: rgb("#64483D"),
    frame-line: rgb("#CAD9D6"),
  )
} else {
  (
    paper: white,
    ink: rgb("#172523"),
    muted: rgb("#495D59"),
    accent: rgb("#21665A"),
    warm: rgb("#914C26"),
    mint: rgb("#8DC0B1"),
    peach: rgb("#F3E0D2"),
    frame-line: white,
  )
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
