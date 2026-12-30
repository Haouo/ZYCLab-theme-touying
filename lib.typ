/// ZYCLab presentation layouts and scientific components for Touying 0.8.1.

#import "theme/slide-api.typ" as slides
#import "theme/component-api.typ" as components

/// Apply the ZYCLab theme as a show rule.
/// - aspect-ratio (str): A Touying aspect ratio such as `"16-9"` or `"4-3"`.
/// - dark (bool): Use the dark page and frame palette.
/// - progress (bool): Show progress in footers without a source.
/// - numbers (bool): Show the current and last slide numbers.
/// - fonts (array, str): Font families in fallback order.
/// - configs (arguments): Touying config dictionaries applied after the theme defaults.
/// - body (content): The deck processed by Touying.
/// -> content
#let zyclab-theme(
  aspect-ratio: "16-9",
  dark: false,
  progress: false,
  numbers: true,
  fonts: ("Inter", "PingFang TC"),
  ..configs,
  body,
) = {
  import "@preview/touying:0.8.1": (
    config-colors, config-common, config-methods, config-page, config-store, themes, touying-slides,
    utils,
  )
  import "theme/design.typ": content-margin, footer-descent, palette, styles
  import "theme/frame.typ": lab-frame
  import "theme/slides.typ": auto-section

  let colors = palette(dark)
  show: touying-slides.with(
    config-page(
      ..utils.page-args-from-aspect-ratio(aspect-ratio),
      margin: content-margin,
      footer-descent: footer-descent,
      fill: colors.paper,
      background: lab-frame(dark: dark),
    ),
    config-common(
      slide-fn: slides.body,
      new-section-slide-fn: auto-section,
      receive-body-for-new-section-slide-fn: true,
      zero-margin-footer: false,
      notes-fn: themes.simple.notes,
    ),
    config-colors(
      primary: colors.accent,
      secondary: colors.warm,
      neutral-lightest: colors.paper,
      neutral-darkest: colors.ink,
      neutral-light: colors.muted,
    ),
    config-store(lab: colors, dark: dark, fonts: fonts, progress: progress, numbers: numbers),
    config-methods(
      init: styles,
      alert: utils.alert-with-primary-color,
      cover: utils.alpha-changing-cover,
    ),
    ..configs,
  )
  body
}
