#import "settings.typ": *

#let render-text-base(config, val) = val

#let render-experience-base(config, val) = {
  for job in val [
    *#job.company* — #job.role \
    #emph(job.date)
    #list(..job.points.map(p => [#p]))
    #v(config.section.entry-spacing)
  ]
}

#let render-projects-base(config, val) = {
  for proj in val [
    *#proj.name* — #proj.type
    #list(..proj.points.map(p => [#p]))
    Репозиторий: \
    #clink-base(config, proj.link)[#proj.link]
    #v(config.section.entry-spacing)
  ]
}

#let render-education-base(config, val) = {
  for edu in val [
    *#edu.institution* \
    #emph(edu.date) \
    #edu.degree
    #v(config.section.entry-spacing)
  ]
}

#let render-portfolio-base(config, val) = {
  clink-base(config, val)[#val]
  v(config.section.block-spacing)
}

#let render-awards-base(config, val) = {
  list(..val.map(award => [
    *#award.name*, \
    #for line in award.details.trim().split("\n").map(p => p.trim()).filter(p => p != "") [
      #line, \
    ]
  ]))
  v(config.section.block-spacing)
}

#let render-skills-base(config, val) = {
  list(..val.map(skill => {
    let skill-list = skill.at("list", default: "")
    if skill-list != "" and skill-list.trim() != "" [
      *#skill.category:* #skill-list
    ] else [
      *#skill.category*
    ]
  }))
}

#let renderers = (
  text: render-text-base,
  experience: render-experience-base,
  projects: render-projects-base,
  education: render-education-base,
  portfolio: render-portfolio-base,
  awards: render-awards-base,
  skills: render-skills-base,
)

#let render-content-base(config, block-type, val) = {
  let renderer = renderers.at(block-type, default: none)
  if renderer == none {
    panic("Неизвестный тип секции: " + block-type + ". Доступные: " + renderers.keys().join(", "))
  }
  renderer(config, val)
}

#let render-section-base(config, section) = [
  #section-heading-base(config, section.title)
  #render-content-base(config, section.type, section.data)
]

#let resume(data) = {
  let config = resolve-config(data.settings)
  show: apply-styles-base.with(config)

  grid(
    columns: config.header.grid-columns,
    align: (left + bottom, right + bottom),
    column-gutter: config.header.grid-gutter,
    [ #text(size: config.header.name-size, weight: "bold")[#data.meta.name] ],
    [ #align(left)[ #text(size: config.header.contacts-size, weight: "bold")[
          #for contact in data.meta.contacts [ #contact \ ]
    ] ] ]
  )

  v(config.header.spacing-after-name)

  text(size: config.header.title-size, weight: "bold")[#data.meta.title]

  v(config.header.spacing-after-title)

  for section in data.center {
    render-section-base(config, section)
  }

  if data.left.len() > 0 or data.right.len() > 0 [
    #grid(
      columns: config.layout.columns,
      gutter: config.layout.gutter,
      [
        #for section in data.left {
          render-section-base(config, section)
        }
      ],
      [
        #for section in data.right {
          render-section-base(config, section)
        }
      ]
    )
  ]
}
