#import "@preview/touying:0.8.1": config-common, config-page, speaker-note
#import "../lib.typ": components, slides, zyclab-theme

#let note-sides = (top: top, bottom: bottom, left: left, right: right)
#let notes-side = sys.inputs.at("notes", default: "none")

#show: zyclab-theme.with(
  aspect-ratio: sys.inputs.at("ratio", default: "4-3"),
  dark: "dark" in sys.inputs,
  config-common(show-notes-on-second-screen: note-sides.at(notes-side, default: none)),
)

#let doi = "https://doi.org/10.12345/" + "LONGDOISUFFIX" * 10 + "end"

#slides.body(title: [Short source], source: [Source in one line])[
  Body and page number
  #speaker-note[
    Private note: 補充統計模型假設。
    #rect(width: 10pt, height: 10pt, fill: rgb("#6f1a34"))
  ]
]

#slides.body(title: [Long DOI], source: link(doi))[This source includes an unbroken DOI suffix.]

#slides.body(
  title: [Multiline sources],
  source: [人工轉錄 \ Data supplement \ Assay protocol \ Repository record],
  config: config-page(
    margin: (bottom: 76pt),
    fill: if "dark" in sys.inputs { rgb("#33253c") } else { rgb("#f7e7f6") },
  ),
)[
  A larger bottom margin is local to this slide.
]

#let sample(width, height, fill, ..args) = {
  let svg = (
    "<svg xmlns='http://www.w3.org/2000/svg' width='" + str(width) +
    "' height='" + str(height) + "'><rect width='100%' height='100%' fill='" + fill + "'/></svg>"
  )
  image(bytes(svg), ..args)
}
#let wide = sample(2500, 400, "#1e43cf", width: 1000pt)
#let tall = sample(260, 2400, "#db4841", height: 1200pt)

#slides.figure(wide, title: [Wide image], caption: [保留橫圖比例 · Wide-field acquisition])

#slides.figure(
  tall,
  title: [A title wrapping across multiple lines in a scientific presentation with CJK 直式影像],
  caption: [
    Image from a time course. The whole image is kept at its original proportions
    so the reader can compare the cells at the top and bottom of the field.
    \ 刺激後的細胞形態 · The full height remains visible.
  ],
)

#slides.body(title: [Bounded panels])[
  #components.panels(
    components.panel(wide, height: 170pt, tag: [A], caption: [Wide field · 橫向取樣]),
    components.panel(tall, height: 170pt, tag: [B], caption: [Long time course · 直向排列]),
  )
]

#slides.equation(
  $ s^2 = 1/(n - 1) sum_(i=1)^n (x_i - overline(x))^2 $,
  title: [Sample variance 樣本變異數],
  terms: components.definitions(($n$, [樣本數 · Sample size]), ($x_i$, [Cell intensity 亮度])),
)

#slides.ending()
