#import "@preview/touying:0.8.1": config-common, config-page, touying-slide, touying-slide-wrapper, utils
#import "design.typ": cover-margin, golden, size, spacing-lg, spacing-md, spacing-xs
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
      block(width: 100%, below: spacing-md,
        text(size.heading, weight: "semibold", heading-text))
    }
    layout-body(title-block, setting(body))
  }
  let self = utils.merge-dicts(self, config-page(footer: slide-footer.with(source)))
  touying-slide(self: self, config: config, repeat: repeat,
    setting: render, composer: composer, ..bodies)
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
#let _cover(render, body, config, closing: false) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(self, config-common(freeze-slide-counter: true),
    config-page(header: none, footer: none, margin: cover-margin,
      ..(if closing { (background: lab-frame(dark: self.store.dark, panel: false),) } else { (:) })))
  touying-slide(self: self, config: config, setting: it => {
    set align(center)
    v(golden * 1fr)
    render(self, it)
    v(1fr)
  }, body)
})

/// Render an unnumbered cover using Touying's document information.
/// - graphic (none, content): Visual to use in place of the title and subtitle.
/// - config (dictionary): Per-slide Touying configuration.
/// - extra (none, content): Additional content below the cover information.
/// -> content
#let title-slide(graphic: none, config: (:), extra: none) = _cover((self, it) => {
  let info = self.info
  let c = self.store.lab
  if graphic == none {
    text(size.title, weight: "semibold", info.title)
    if info.subtitle != none { v(spacing-xs); text(size.subtitle, fill: c.muted, info.subtitle) }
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

/// Render an unnumbered section divider.
/// - body (content): Section title or divider content.
/// - graphic (none, content): Optional visual in a narrower column beside the title.
/// - config (dictionary): Per-slide Touying configuration.
/// -> content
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

/// Render an unnumbered closing slide with the full diagonal background.
/// - title (content): Main closing message.
/// - subtitle (none, content): Additional line below the message.
/// - config (dictionary): Per-slide Touying configuration.
/// -> content
#let ending-slide(title: [THANKS], subtitle: none, config: (:)) = _cover((self, it) => {
  text(size.display, weight: "semibold", it)
  if subtitle != none { v(spacing-md); subtitle }
}, title, config, closing: true)

/// Fit a graphic and caption into the remaining body area after the title.
/// - fig (content, function): Image, plot, or composed graphic body.
/// - title (auto, none, content): Optional slide title.
/// - caption (none, content): Caption laid out at a fixed type size below the graphic.
/// - args (arguments): Additional named options from `slide`.
/// -> content
#let figure-slide(fig, title: none, caption: none, ..args) = {
  let figure-layout(heading, graphic) = layout(area => {
    let heading-height = if heading == none { 0pt } else {
      std.measure(width: area.width, heading).height + spacing-md
    }
    let panel-height = area.height - heading-height
    assert(panel-height > 0pt, message: "Figure title leaves no room for the panel.")
    let panel = block(width: area.width, height: panel-height, above: 0pt, below: 0pt,
      align(center + horizon, fit-panel(graphic, panel-caption(none, caption))))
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
  ..args, body,
)
