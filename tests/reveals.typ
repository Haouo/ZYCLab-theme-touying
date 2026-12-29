#import "@preview/touying:0.8.1": config-common, only, pause, uncover, utils
#import "../lib.typ": components, slides, zyclab-theme

#show: zyclab-theme.with(config-common(handout: "handout" in sys.inputs))

#let marker(color) = rect(width: 18pt, height: 9pt, fill: rgb(color))

#slides.body(title: [Pause inside a question])[
  #components.question[
    First
    #pause
    #marker("#c72045")
  ]
]

#slides.comparison(
  [Left #pause #marker("#395ac7")],
  [Right],
  title: [Comparison],
)

#slides.body(
  title: [Custom composer],
  composer: grid.with(columns: (1fr, 2fr)),
  [
    #components.panel[
      #components.finding[
        #only(1)[#marker("#a62563")]
        #uncover("2-")[#marker("#927819")]
      ]
    ]
  ],
  self => utils.uncover(self: self, "2-", utils.only(self: self, "2-", marker("#136a32"))),
)
