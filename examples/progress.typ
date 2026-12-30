#import "@preview/touying:0.8.1": config-common, config-info, pause, speaker-note
#import "../lib.typ": components, slides, zyclab-theme

#show: zyclab-theme.with(
  config-info(
    title: [資料整合進度],
    subtitle: [Fish acute toxicity],
    author: [ZYCLab],
    date: datetime.today(),
  ),
  config-common(
    handout: "handout" in sys.inputs,
    show-notes-on-second-screen: if "notes" in sys.inputs { right } else { none },
  ),
)

#slides.title()
= Evidence integration
== 哪些欄位決定兩筆觀察是否可比較？

#components.panels(
  components.callout(title: [Exposure])[物種、暴露時間與試驗介質],
  components.callout(title: [Endpoint])[終點定義、濃度單位與測量方式],
)
#pause
#components.question[同一份研究被不同資料庫收錄時，如何保留原始出處？]
#speaker-note[請組員分享一組疑似重複的紀錄。]

#slides.figure(
  grid(
    columns: (auto, auto, auto, auto, auto),
    gutter: 12pt,
    align: horizon,
    components.callout[Raw records],
    [→],
    components.callout[Unit checks],
    [→],
    components.callout[Review queue],
  ),
  title: [保留原始紀錄，另外儲存每次轉換的依據],
  caption: [Proposed review workflow],
)

#slides.body(title: [Next steps], composer: (1fr, 1fr))[
  *資料整理*

  - 核對來源
  - 標記缺值
][
  *人工審查*

  - 建立抽樣清單
  - 確認例外規則
]
#slides.ending(title: [Discussion])
