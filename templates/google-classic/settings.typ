#import "../../tools/config.typ": merge-config, infer-value

#let defaults = infer-value(yaml("defaults.yaml"))

// Разрешает пользовательский конфиг поверх дефолтов.
#let resolve-config(user) = merge-config(defaults, infer-value(user))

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
