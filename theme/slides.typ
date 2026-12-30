#import "@preview/touying:0.8.1": (
  config-common, config-page, touying-slide, touying-slide-wrapper, utils,
)
#import "design.typ": (
  cover-margin, golden, margin as body-margin, size, spacing-lg, spacing-md, spacing-xs,
)
#import "components.typ": callout, fit-panel, panel-caption
#import "frame.typ": lab-frame
#import "footer.typ": slide-footer

// A normal-flow heading grows with its contents. Touying parses the original
// bodies first, including pause/only and custom column composers.
#let _slide(
  layout-body,
  title: auto,
  source: none,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  let render(body) = {
    let title-block = if title != none {
      let heading-text = if title == auto {
        utils.display-current-heading(level: 2, depth: self.slide-level)
      } else {
        place(hide(heading(level: self.slide-level, outlined: false, bookmarked: false, title)))
        title
      }
      block(width: 100%, below: spacing-md, text(size.heading, weight: "semibold", heading-text))
    }
    layout-body(title-block, setting(body))
  }
  let self = utils.merge-dicts(self, config-page(footer: slide-footer.with(source)))
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: render,
    composer: composer,
    ..bodies,
  )
})

/// Render a slide from one or more original bodies. Touying parses each
/// body before passing the composed subslide to setting.
/// - title (auto, none, content): Use the current heading, hide the title, or supply a title.
/// - source (none, content, str): Footer attribution that replaces the progress bar.
/// - config (dictionary): Per-slide Touying configuration, such as `config-page(fill: ...)`.
/// - repeat (auto, int): Automatic or explicit number of animation steps.
/// - setting (function): Transform each composed subslide body.
/// - composer (auto, array, int, function): How to arrange multiple bodies.
/// - bodies (arguments): Slide content blocks or Touying body callbacks.
/// -> content
#let slide(
  title: auto,
  source: none,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = _slide(
  (heading, body) => heading + body,
  title: title,
  source: source,
  config: config,
  repeat: repeat,
  setting: setting,
  composer: composer,
  ..bodies,
)

// Only covers, dividers and closing slides opt out of normal numbering.
#let _cover-state(self, margin: cover-margin, closing: false) = utils.merge-dicts(
  self,
  config-common(freeze-slide-counter: true),
  config-page(
    header: none,
    footer: none,
    margin: margin,
    ..(if closing { (background: lab-frame(dark: self.store.dark, panel: false)) } else { (:) }),
  ),
)

#let _cover(render, body, config, margin: cover-margin, closing: false) = touying-slide-wrapper(
  self => {
    let self = _cover-state(self, margin: margin, closing: closing)
    touying-slide(
      self: self,
      config: config,
      setting: it => {
        set align(center)
        v(golden * 1fr)
        render(self, it)
        v(1fr)
      },
      body,
    )
  },
)

/// Render a single unnumbered, left-aligned cover using Touying's document information.
/// - graphic (none, content): Visual to use in place of the title and subtitle.
/// - config (dictionary): Per-slide Touying configuration.
/// - extra (none, content): Additional content below the cover information.
/// -> content
#let title-slide(graphic: none, config: (:), extra: none) = touying-slide-wrapper(self => {
  let self = _cover-state(self, margin: (x: cover-margin, y: 32pt))
  let info = self.info
  let c = self.store.lab

  // The left-aligned hierarchy and full-width rule follow Calmly's Moloch cover.
  let cover(it, scale) = {
    set par(leading: 0.45em)
    if graphic == none {
      text(size.title * scale, weight: "semibold", info.title)
      if info.subtitle != none {
        v(spacing-xs * scale)
        text(size.subtitle, fill: c.muted, info.subtitle)
      }
    } else {
      graphic
    }
    v(spacing-md * scale)
    line(length: 100%, stroke: 1pt + c.accent)
    v(spacing-md * scale)
    if info.author != none {
      text(size.body, weight: "medium", info.author)
    }
    set text(size.caption, fill: c.muted)
    if info.institution != none {
      v(spacing-xs * scale)
      info.institution
    }
    if info.date != none {
      v(spacing-xs * scale)
      if type(info.date) == datetime {
        info.date.display("[weekday], [year]-[month]-[day]")
      } else {
        info.date
      }
    }
    if extra != none {
      v(spacing-md * scale)
      it
    }
  }

  touying-slide(
    self: self,
    config: config,
    setting: it => layout(area => {
      // Keep metadata at its normal size. Compact the heading and gaps before
      // rejecting a cover that cannot fit, rather than paginating or clipping.
      for scale in (1, 0.9, 0.8) {
        let candidate = cover(it, scale)
        if std.measure(width: area.width, candidate).height <= area.height {
          return block(
            width: 100%,
            height: 100%,
            above: 0pt,
            below: 0pt,
            align(left + horizon, candidate),
          )
        }
      }
      panic(
        "Title slide content does not fit. Shorten the title or extra content, or supply a smaller graphic.",
      )
    }),
    [#extra],
  )
})

/// Render an unnumbered section divider with a left-aligned, underlined title.
/// - body (content): Section title or divider content.
/// - graphic (none, content): Optional visual in a narrower column beside the title.
/// - config (dictionary): Per-slide Touying configuration.
/// -> content
#let section-slide(body, graphic: none, config: (:)) = _cover(
  (self, it) => {
    set align(left)
    let title = underline(
      stroke: 1pt + self.store.lab.accent,
      offset: 9pt,
      evade: false,
      text(size.title, weight: "semibold", it),
    )
    if graphic == none {
      title
    } else {
      grid(
        columns: (golden * 1fr, 1fr),
        gutter: spacing-lg,
        align(left + horizon, title), align(center + horizon, graphic),
      )
    }
  },
  body,
  config,
  margin: (x: body-margin, y: cover-margin),
)

#let auto-section(config: (:), body) = section-slide(config: config)[
  #utils.display-current-heading(level: 1)
  #body
]

/// Render an unnumbered closing slide with the full diagonal background.
/// - title (content): Main closing message.
/// - subtitle (none, content): Additional line below the message.
/// - config (dictionary): Per-slide Touying configuration.
/// -> content
#let ending-slide(title: [THANKS], subtitle: none, config: (:)) = _cover(
  (self, it) => {
    text(size.display, weight: "semibold", it)
    if subtitle != none {
      v(spacing-md)
      subtitle
    }
  },
  title,
  config,
  closing: true,
)

/// Fit a graphic and caption into the remaining body area after the title.
/// - fig (content, function): Image, plot, or composed graphic body.
/// - title (auto, none, content): Optional slide title.
/// - caption (none, content): Caption laid out at a fixed type size below the graphic.
/// - args (arguments): Additional named options from `slide`.
/// -> content
#let figure-slide(fig, title: none, caption: none, ..args) = {
  let figure-layout(heading, graphic) = layout(area => {
    let heading-height = if heading == none {
      0pt
    } else {
      std.measure(width: area.width, heading).height + spacing-md
    }
    let panel-height = area.height - heading-height
    assert(panel-height > 0pt, message: "Figure title leaves no room for the panel.")
    let panel = block(width: area.width, height: panel-height, above: 0pt, below: 0pt, align(
      center + horizon,
      fit-panel(graphic, panel-caption(none, caption)),
    ))
    if heading == none { panel } else { stack(spacing: spacing-md, heading, panel) }
  })
  _slide(figure-layout, title: title, ..args, fig)
}

/// Compose two equally wide columns with Touying's slide composer.
/// - a (content, function): Left column body.
/// - b (content, function): Right column body.
/// - title (auto, none, content): Optional slide title.
/// - args (arguments): Additional named options from `slide`.
/// -> content
#let comparison-slide(a, b, title: none, ..args) = slide(
  title: title,
  composer: (1fr, 1fr),
  setting: body => align(horizon, body),
  ..args,
  a,
  b,
)

/// Display an equation above optional definitions or explanatory text.
/// - eq (content, function): The equation body.
/// - title (auto, none, content): Optional slide title.
/// - terms (none, content): Definitions displayed in a callout below the equation.
/// - args (arguments): Additional named options from `slide`.
/// -> content
#let equation-slide(eq, title: none, terms: none, ..args) = slide(
  title: title,
  setting: body => {
    v(1fr)
    align(center, body)
    if terms != none {
      v(spacing-lg)
      callout(terms)
    }
    v(1fr)
  },
  ..args,
  eq,
)

/// Let Typst paginate one native bibliography across continuation pages.
/// - body (content): A native `bibliography(..., title: none)` or other reference content.
/// - title (auto, none, content): Heading shown on the first references page.
/// - config (dictionary): Per-slide Touying configuration. Pagination defaults to enabled.
/// - args (arguments): Additional named options from `slide`.
/// -> content
#let references-slide(body, title: [References], config: (:), ..args) = slide(
  title: title,
  config: utils.merge-dicts(config-common(breakable: true), config),
  setting: it => text(size.caption, it),
  ..args,
  body,
)
