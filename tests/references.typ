#import "@preview/touying:0.8.1": config-common
#import "../lib.typ": *

#show: zyclab-theme.with(aspect-ratio: "4-3", config-common(breakable: false))

#let records = range(40).map(index => (
  "paper" + str(index) + ":\n  type: article\n  title: Entry " + str(index) +
  " on the reproducibility of scientific records and time resolved imaging\n" +
  "  author: Example, Alex\n  date: 2020\n"
)).join()

#slide(title: [Citation links to the bibliography])[See @paper39.]
#references-slide(bibliography(bytes(records), title: none, style: "ieee", full: true))
#ending-slide()
