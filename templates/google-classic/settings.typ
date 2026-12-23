#import "../../tools/config.typ": merge-config, coerce-config

// Дефолтные настройки шаблона google-classic.
#let defaults = (
  page: (
    paper: "a4",
    margin: (
      left: 1.5cm,
      right: 1cm,
      top: 1.5cm,
      bottom: 1.5cm,
    ),
  ),
  text: (
    font: "Liberation Serif",
    size: 12pt,
    justify: false,
    leading: 0.55em,
  ),
  colors: (
    link: rgb("#0055CC"),
    heading: rgb("#2B579A"),
    header-line: rgb("#2B579A"),
    section-line: rgb("#2B579A"),
  ),
  header: (
    name-size: 40pt,
    title-size: 16pt,
    contacts-size: 12pt,
    spacing-after-name: 0.4em,
    spacing-after-title: 1em,
    spacing-after-contacts: 0em,
    grid-columns: (auto, 1fr),
    grid-gutter: 1.5em,
    line-stroke: 0pt,
    line-spacing-after: 0em,
  ),
  section: (
    heading-size: 11pt,
    spacing-above: 1.2em,
    spacing-below: 0.5em,
    line-stroke: 0pt,
    line-spacing-before: -0.35em,
    line-spacing-after: -0.15em,
    entry-spacing: 0.5em,
    block-spacing: 1em,
  ),
  layout: (
    columns: (65%, 35%),
    gutter: 2em,
  ),
)

// Разрешает пользовательский конфиг поверх дефолтов.
#let resolve-config(user) = {
  let merged = merge-config(defaults, user)
  coerce-config(merged, defaults)
}

#let apply-styles-base(config, doc) = {
  set page(
    paper: config.page.paper,
    margin: config.page.margin,
  )
  set text(font: config.text.font, size: config.text.size)
  set par(justify: config.text.justify, leading: config.text.leading)
  doc
}

#let clink-base(config, url, body) = link(
  url,
  underline(text(fill: config.colors.link, body))
)

#let section-heading-base(config, title) = block(
  width: 100%,
  above: config.section.spacing-above,
  below: config.section.spacing-below,
)[
  #text(size: config.section.heading-size, weight: "bold", fill: config.colors.heading)[#upper(title)]
  #if config.section.line-stroke > 0pt [
    #v(config.section.line-spacing-before)
    #line(length: 100%, stroke: (paint: config.colors.section-line, thickness: config.section.line-stroke))
    #v(config.section.line-spacing-after)
  ]
]
