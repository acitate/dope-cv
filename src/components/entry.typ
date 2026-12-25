// One implementation for experience, education, and project entries. Each
// entry type is this function bound to its own resolved style section.

#import "../primitives/text.typ": apply-case, styled, text-args
#import "../primitives/content.typ": join-present, present
#import "../primitives/layout.typ": split-row, stack-blocks

/// The styled parts of an entry, keyed by name; missing parts are none.
#let entry-parts(style, fields) = {
  let parts = (:)
  for name in ("title", "location", "date", "description") {
    let value = fields.at(name)
    parts.insert(name, if present(value) { styled(style.at(name), value) } else { none })
  }
  if parts.title != none and present(fields.link) {
    parts.title = link(fields.link, parts.title)
  }
  parts
}

/// The heading rows as (left, right) content pairs, with empty rows dropped.
/// `skip` names parts that the layout shows elsewhere.
#let heading-rows(style, parts, skip: ()) = {
  let pick(name) = if name == "none" or name in skip { none } else { parts.at(name) }
  style
    .rows
    .map(((left, right)) => (pick(left), pick(right)))
    .filter(((left, right)) => present(left) or present(right))
}

#let stacked-rows(style, rows) = stack-blocks(
  rows.map(((left, right)) => split-row(left, right)),
  style.row-spacing,
)

/// One function per layout: (style, parts) -> heading content.
#let layouts = (
  two-line: (style, parts) => stacked-rows(style, heading-rows(style, parts)),
  single-line: (style, parts) => {
    let rows = heading-rows(style, parts)
    let separator = styled(style.title, style.separator)
    split-row(
      join-present(rows.map(r => r.at(0)), separator),
      join-present(rows.map(r => r.at(1)), separator),
    )
  },
  date-column: (style, parts) => grid(
    columns: (style.date-column-width, 1fr),
    column-gutter: style.column-gutter,
    // A narrow column: never stretch a date range across it.
    { set par(justify: false); parts.date },
    stacked-rows(style, heading-rows(style, parts, skip: ("date",))),
  ),
)

#let entry-body(style, body) = {
  let part = style.body
  let bullet = style.bullet
  set text(..text-args(part))
  set par(leading: part.leading, spacing: part.paragraph-spacing)
  set list(
    marker: styled(bullet, bullet.marker),
    indent: bullet.indent,
    body-indent: bullet.body-indent,
  )
  apply-case(part, body)
}

/// style: the resolved style section of one entry type.
#let entry(
  style,
  title: none,
  location: none,
  date: none,
  description: none,
  link: none,
  body,
) = {
  let parts = entry-parts(
    style,
    (title: title, location: location, date: date, description: description, link: link),
  )
  let heading = (layouts.at(style.layout))(style, parts)
  let has-body = present(body)
  // In the date-column layout the body sits under the heading in the right
  // column, so it lines up with the title.
  if style.layout == "date-column" and has-body {
    block(above: style.space-above, below: style.space-below, width: 100%, breakable: true, grid(
      columns: (style.date-column-width, 1fr),
      column-gutter: style.column-gutter,
      // A narrow column: never stretch a date range across it.
      { set par(justify: false); parts.date },
      {
        stacked-rows(style, heading-rows(style, parts, skip: ("date",)))
        block(above: style.body.space-above, below: 0pt, width: 100%, entry-body(style, body))
      },
    ))
    return
  }
  block(
    above: style.space-above,
    below: if has-body { 0pt } else { style.space-below },
    sticky: style.keep-together and has-body,
    width: 100%,
    heading,
  )
  if has-body {
    block(above: style.body.space-above, below: style.space-below, width: 100%, entry-body(style, body))
  }
}
