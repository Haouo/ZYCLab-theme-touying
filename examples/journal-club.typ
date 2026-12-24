#import "@preview/touying:0.8.1": *
#import "../lib.typ": *
#import "../lit-manage/lib.typ": library
#let (title, short, register, ..) = library(yaml("bib.yaml"))
#let paper = <chang>
#show: zyclab-theme.with(
  dark: "dark" in sys.inputs,
  aspect-ratio: sys.inputs.at("ratio", default: "16-9"),
  progress: true,
  config-info(title: title(paper), subtitle: short(paper),
    author: [ZYCLab · Journal Club], institution: [Illustrative paper and data]),
)
#title-slide()

#let sample(values) = grid(
  columns: (auto,) * 4, gutter: 12pt,
  ..values.map(x => circle(radius: 19pt, fill: rgb("#419A88").transparentize(x * 1%))),
)
#let a = sample((42, 38, 40, 40, 42, 38, 40, 40))
#let b = sample((70, 10, 70, 10, 70, 10, 70, 10))
#section-slide(graphic: b)[Beyond the mean]

#comparison-slide(
  panel(a, tag: [A], caption: [Control]),
  panel(b, tag: [B], caption: [Treatment]),
  title: [Two wells with the same mean intensity],
  source: [#register(paper)#short(paper) · simulated data],
)

#equation-slide(
  $ s^2 = 1/(n - 1) sum_(i=1)^n (x_i - overline(x))^2 $,
  title: [How much do the cells vary within a well?],
  terms: definitions(($n$, [Number of cells]), ($x_i$, [Intensity of cell $i$]),
    ($overline(x)$, [Mean intensity in the well])),
)

#slide(title: [What does a larger variance tell us?])[
  #finding[The treated well has a wider spread in this example.]
  #pause
  #limitation[Variance alone cannot distinguish two subpopulations from a single broad distribution.]
]

#references-slide(bibliography("bib.yaml", title: none))
#ending-slide(title: [Discussion], subtitle: [Which feature would you test next?])
