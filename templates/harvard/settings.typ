#import "../../tools/config.typ": merge-config, coerce-config

// Дефолтные настройки шаблона harvard.
#let defaults = (
  page: (
    paper: "a4",
    margin: (
      left: 1.5cm,
      right: 1.5cm,
      top: 1.5cm,
      bottom: 1.5cm,
    ),
  ),
  text: (
    font: "Liberation Serif",
    size: 10pt,
    justify: true,
    leading: 0.5em,
  ),
  colors: (
    link: rgb("#000000"),
    heading: rgb("#000000"),
    header-line: rgb("#000000"),
    section-line: rgb("#000000"),
  ),
  header: (
    name-size: 22pt,
    title-size: 12pt,
    contacts-size: 10pt,
    spacing-after-name: 0.3em,
    spacing-after-title: 0.5em,
    spacing-after-contacts: 0.8em,
    grid-columns: (),
    grid-gutter: 0em,
    line-stroke: 1pt,
    line-spacing-after: 0.4em,
  ),
  section: (
    heading-size: 11pt,
    spacing-above: 1em,
    spacing-below: 0.4em,
    line-stroke: 0.5pt,
    line-spacing-before: -0.35em,
    line-spacing-after: -0.15em,
    entry-spacing: 0.5em,
    block-spacing: 0em,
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

#let clink-base(config, url, body) = link(url, underline(text(fill: config.colors.link, body)))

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
