#import "@preview/touying:0.8.1": config-info, pause
#import "../lib.typ": components, slides, zyclab-theme
#import "../lit-manage/lib.typ": library
#let (title, short, register, ..) = library(yaml("bib.yaml"))
#let paper = <chang>
#show: zyclab-theme.with(
  dark: "dark" in sys.inputs,
  aspect-ratio: sys.inputs.at("ratio", default: "16-9"),
  progress: true,
  config-info(
    title: title(paper),
    subtitle: short(paper),
    author: [ZYCLab · Journal Club],
    institution: [Illustrative paper and data],
  ),
)
#slides.title()

#let sample(values) = grid(
  columns: (auto,) * 4, gutter: 12pt,
  ..values.map(x => circle(radius: 19pt, fill: rgb("#419A88").transparentize(x * 1%))),
)
#let a = sample((42, 38, 40, 40, 42, 38, 40, 40))
#let b = sample((70, 10, 70, 10, 70, 10, 70, 10))
#slides.section(graphic: b)[Beyond the mean]

#slides.comparison(
  components.panel(a, tag: [A], caption: [Control]),
  components.panel(b, tag: [B], caption: [Treatment]),
  title: [Two wells with the same mean intensity],
  source: [#register(paper)#short(paper) · simulated data],
)

#slides.equation(
  $ s^2 = 1/(n - 1) sum_(i=1)^n (x_i - overline(x))^2 $,
  title: [How much do the cells vary within a well?],
  terms: components.definitions(
    ($n$, [Number of cells]),
    ($x_i$, [Intensity of cell $i$]),
    ($overline(x)$, [Mean intensity in the well]),
  ),
)

#slides.body(title: [What does a larger variance tell us?])[
  #components.finding[The treated well has a wider spread in this example.]
  #pause
  #components.limitation[Variance alone cannot distinguish two subpopulations from a single broad distribution.]
]

#slides.references(bibliography("bib.yaml", title: none))
#slides.ending(title: [Discussion], subtitle: [Which feature would you test next?])
