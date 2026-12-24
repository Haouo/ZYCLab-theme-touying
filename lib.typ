#import "@preview/touying:0.8.1": *
#import "theme/design.typ": *
#import "theme/frame.typ": lab-frame
#import "theme/slides.typ" as layouts
#import "theme/components.typ" as widgets

// Explicit public surface. Import Touying separately for its own API.
#let slide = layouts.slide
#let title-slide = layouts.title-slide
#let section-slide = layouts.section-slide
#let ending-slide = layouts.ending-slide
#let figure-slide = layouts.figure-slide
#let comparison-slide = layouts.comparison-slide
#let equation-slide = layouts.equation-slide
#let references-slide = layouts.references-slide
#let panel = widgets.panel
#let panels = widgets.panels
#let definitions = widgets.definitions
#let callout = widgets.callout
#let finding = widgets.finding
#let question = widgets.question
#let limitation = widgets.limitation

#let zyclab-theme(aspect-ratio: "16-9", dark: false, progress: false, numbers: true,
  fonts: ("Inter", "PingFang TC"), ..args, body) = {
  let c = palette(dark)
  show: touying-slides.with(
    config-page(..utils.page-args-from-aspect-ratio(aspect-ratio),
      margin: (x: margin, top: 32pt, bottom: 40pt), footer-descent: 7pt,
      fill: c.paper, background: lab-frame(dark: dark)),
    config-common(slide-fn: slide, new-section-slide-fn: layouts.auto-section,
      receive-body-for-new-section-slide-fn: true, zero-margin-footer: false,
      notes-fn: themes.simple.notes),
    config-colors(primary: c.accent, secondary: c.warm, neutral-lightest: c.paper,
      neutral-darkest: c.ink, neutral-light: c.muted),
    config-store(lab: c, dark: dark, fonts: fonts, progress: progress, numbers: numbers),
    config-methods(init: styles, alert: utils.alert-with-primary-color,
      cover: utils.alpha-changing-cover),
    ..args,
  )
  body
}
