#import "@preview/touying:0.8.1": *
#import "design.typ": *
#import "components.typ": panel, panels, callout
#import "frame.typ": lab-frame

#let _footer(source, self) = context {
  let c = self.store.lab
  set text(size.foot, fill: c.muted)
  let page-no = [#utils.slide-counter.display() / #utils.last-slide-number]
  grid(columns: (1fr, auto), column-gutter: spacing-md, align: horizon,
    if source != none { source }
    else if self.store.progress { components.progress-bar(c.accent, c.muted.transparentize(80%)) },
    if self.store.numbers { page-no })
}

// A normal-flow heading grows with its contents. Touying parses the original
// bodies first, including pause/only and custom column composers.
#let slide(title: auto, source: none, config: (:), repeat: auto,
  setting: it => it, composer: auto, ..bodies) = touying-slide-wrapper(self => {
  let render(body) = {
    if title != none {
      let heading-text = if title == auto {
        utils.display-current-heading(level: 2, depth: self.slide-level)
      } else {
        place(hide(heading(level: self.slide-level, outlined: false, bookmarked: false, title)))
        title
      }
      block(width: 100%, below: spacing-md,
        text(size.heading, weight: "semibold", heading-text))
    }
    setting(body)
  }
  let self = utils.merge-dicts(self, config-page(footer: _footer.with(source)))
  touying-slide(self: self, config: config, repeat: repeat,
    setting: render, composer: composer, ..bodies)
})

// Only covers, dividers and closing slides opt out of normal numbering.
#let _cover(render, body, config, closing: false) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(self, config-common(freeze-slide-counter: true),
    config-page(header: none, footer: none, margin: 64pt,
      ..(if closing { (background: lab-frame(dark: self.store.dark, panel: false),) } else { (:) })))
  touying-slide(self: self, config: config, setting: it => {
    set align(center)
    v(golden * 1fr)
    render(self, it)
    v(1fr)
  }, body)
})

#let title-slide(graphic: none, config: (:), extra: none) = _cover((self, it) => {
  let info = self.info
  let c = self.store.lab
  if graphic == none {
    text(size.title, weight: "semibold", info.title)
    if info.subtitle != none { v(spacing-xs); text(18pt, fill: c.muted, info.subtitle) }
  } else { graphic }
  v(spacing-lg)
  line(length: 56pt, stroke: 2pt + c.accent)
  v(spacing-md)
  info.author
  set text(size.caption, fill: c.muted)
  if info.institution != none { v(spacing-xs); info.institution }
  if info.date != none {
    v(spacing-xs)
    if type(info.date) == datetime { info.date.display("[year]-[month]-[day]") } else { info.date }
  }
  it
}, [#extra], config)

#let section-slide(body, graphic: none, config: (:)) = _cover((self, it) => {
  let title = text(size.title, weight: "semibold", it)
  if graphic == none { title } else {
    grid(columns: (golden * 1fr, 1fr), gutter: spacing-lg,
      align(left + horizon, title), align(center + horizon, graphic))
  }
}, body, config)

#let auto-section(config: (:), body) = section-slide(config: config)[
  #utils.display-current-heading(level: 1)
  #body
]

#let ending-slide(title: [THANKS], subtitle: none, config: (:)) = _cover((self, it) => {
  text(size.display, weight: "semibold", it)
  if subtitle != none { v(spacing-md); subtitle }
}, title, config, closing: true)

#let figure-slide(fig, title: none, caption: none, ..args) = slide(
  title: title, setting: it => align(center + horizon, panel(it, caption: caption)), ..args, fig)

#let comparison-slide(a, b, title: none, ..args) = slide(
  title: title, composer: (1fr, 1fr), setting: it => align(horizon, it), ..args, a, b)

#let equation-slide(eq, title: none, terms: none, ..args) = slide(
  title: title, setting: it => {
    v(1fr)
    align(center, it)
    if terms != none { v(spacing-lg); callout(terms) }
    v(1fr)
  }, ..args, eq)

#let references-slide(body, title: [References], ..args) = slide(
  title: title, setting: it => text(size.caption, it), ..args, body)
