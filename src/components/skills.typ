// Skills: rows, grid, or tags.

#import "../primitives/text.typ": styled
#import "../primitives/content.typ": present

/// A skill is a string, strong(...) content to highlight it, or
/// (name: ..., highlight: true).
#let skill-item(style, skill) = {
  let highlighted = false
  let name = skill
  if type(skill) == dictionary {
    name = skill.name
    highlighted = skill.at("highlight", default: false)
  } else if type(skill) == content and skill.func() == strong {
    name = skill.body
    highlighted = true
  }
  styled(if highlighted { style.highlighted-item } else { style.item }, name)
}

#let item-list(style, skills) = {
  skills.filter(present).map(s => skill-item(style, s)).join(styled(style.separator, style.separator.symbol))
}

#let category(style, name) = text(hyphenate: style.category.hyphenate, styled(style.category, name))

#let tag(style, skill) = box(
  fill: style.tag-fill,
  stroke: style.tag-border,
  inset: style.tag-inset,
  radius: style.tag-radius,
  skill-item(style, skill),
)

/// One function per layout: (style, pairs of (category, skills)) -> content.
#let layouts = (
  rows: (style, pairs) => grid(
    columns: (style.category-width, style.items-width),
    column-gutter: style.gutter,
    row-gutter: style.row-spacing,
    ..pairs.map(((name, skills)) => (category(style, name), item-list(style, skills))).flatten(),
  ),
  grid: (style, pairs) => grid(
    columns: (1fr,) * calc.min(style.columns, calc.max(pairs.len(), 1)),
    column-gutter: style.gutter,
    row-gutter: style.row-spacing,
    ..pairs.map(((name, skills)) => {
      category(style, name)
      linebreak()
      item-list(style, skills)
    }),
  ),
  tags: (style, pairs) => grid(
    columns: (style.category-width, style.items-width),
    column-gutter: style.gutter,
    row-gutter: style.row-spacing,
    align: (left + horizon, left),
    ..pairs
      .map(((name, skills)) => (
        category(style, name),
        skills.filter(present).map(s => tag(style, s)).join(h(style.tag-spacing)),
      ))
      .flatten(),
  ),
)

/// style: resolved [skills]. categories: a dictionary from category name to
/// a list of skills, shown in the order written.
#let skills(style, categories) = {
  let pairs = categories.pairs().filter(((name, skills)) => present(skills))
  if pairs.len() == 0 { return }
  block(above: style.space-above, below: style.space-below, width: 100%, (layouts.at(style.layout))(style, pairs))
}
