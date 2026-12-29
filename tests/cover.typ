#import "@preview/touying:0.8.1": config-info
#import "../lib.typ": slides, zyclab-theme

#show: zyclab-theme.with(
  aspect-ratio: sys.inputs.at("ratio", default: "16-9"),
  dark: "graphic" in sys.inputs,
  config-info(
    title: text(fill: rgb("#b32852"))[
      Building and Maintaining a High-Quality Toxicological Database: Systematic
      Evidence Acquisition, Reliable Screening, and Human-Computer Collaboration
    ],
    subtitle: [Journal Club],
    author: [研究員 Alex Example],
    institution: text(fill: rgb("#4c678a"))[Institute of Biomedical Sciences],
    date: datetime(year: 2027, month: 2, day: 4),
  ),
)

#slides.title(
  graphic: if "graphic" in sys.inputs { rect(width: 140pt, height: 72pt, fill: rgb("#488e73")) },
  extra: rect(width: 14pt, height: 9pt, fill: rgb("#5637af")),
)
