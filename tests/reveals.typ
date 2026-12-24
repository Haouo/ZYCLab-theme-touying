#import "@preview/touying:0.8.1": config-common, only, pause, uncover, utils
#import "../lib.typ": *

#show: zyclab-theme.with(config-common(handout: "handout" in sys.inputs))

#let marker(color) = rect(width: 18pt, height: 9pt, fill: rgb(color))

#slide(title: [Pause inside a question])[
  #question[
    First
    #pause
    #marker("#c72045")
  ]
]

#comparison-slide(
  [Left #pause #marker("#395ac7")],
  [Right],
  title: [Comparison],
)

#slide(
  title: [Custom composer],
  composer: grid.with(columns: (1fr, 2fr)),
  [
    #panel[
      #finding[
        #only(1)[#marker("#a62563")]
        #uncover("2-")[#marker("#927819")]
      ]
    ]
  ],
  self => utils.uncover(self: self, "2-", utils.only(self: self, "2-", marker("#136a32"))),
)
