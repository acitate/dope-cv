// The document header: name, positions, address, contacts, and picture.

#import "../primitives/text.typ": styled
#import "../primitives/content.typ": present
#import "../primitives/layout.typ": horizontal, vertical
#import "../primitives/graphics.typ": icon, icon-label

#let name-row(style, person) = {
  let first = styled(style.first-name, person.first-name)
  let last = styled(style.last-name, person.last-name)
  let separator = if style.name-separator == "auto" { person.name-join } else { style.name-separator }
  let (a, b) = if person.name-order == "family-first" { (last, first) } else { (first, last) }
  a + styled(style.last-name, separator) + b
}

#let positions-row(style, positions) = {
  if not present(positions) { return none }
  let part = style.positions
  let joined = if type(positions) == array {
    positions.filter(present).join(styled(part, part.separator))
  } else { positions }
  styled(part, joined)
}

#let address-row(style, address, icon-style) = {
  if not present(address) { return none }
  let part = style.address
  let body = styled(part, address)
  if part.show-icon {
    let symbol = icon(part.icon, color: icon-style.color, size: icon-style.size)
    text(size: part.size, icon-label(symbol, body, icon-style.gap))
  } else { body }
}

/// The text column: the rows in `order`, missing rows skipped.
#let text-block(style, rows) = {
  let align-to = horizontal.at(style.alignment)
  let visible = style.order.filter(name => present(rows.at(name, default: none)))
  for (index, name) in visible.enumerate() {
    let above = if index == 0 { 0pt } else if visible.at(index - 1) == "name" {
      style.name-space-below
    } else { style.row-spacing }
    block(above: above, below: 0pt, width: 100%, align(align-to, rows.at(name)))
  }
}

#let picture-cell(style, picture) = align(
  horizontal.at(style.picture.alignment) + vertical.at(style.picture.vertical-alignment),
  picture,
)

#let text-cell(style, body) = align(vertical.at(style.vertical-alignment), body)

/// One function per layout. Add a layout by adding a function here and its
/// name to `header.layout` in schema.typ.
#let layouts = (
  picture-right: (style, body, picture) => grid(
    columns: (style.text-column-width, style.picture-column-width),
    rows: style.height,
    column-gutter: style.gutter,
    text-cell(style, body), picture-cell(style, picture),
  ),
  picture-left: (style, body, picture) => grid(
    columns: (style.picture-column-width, style.text-column-width),
    rows: style.height,
    column-gutter: style.gutter,
    picture-cell(style, picture), text-cell(style, body),
  ),
  picture-top: (style, body, picture) => block(height: style.height, width: 100%, {
    block(below: style.gutter, width: 100%, align(horizontal.at(style.picture.alignment), picture))
    body
  }),
  no-picture: (style, body, picture) => block(height: style.height, width: 100%, body),
)

/// style: resolved [header]. person: (first-name, last-name, positions,
/// address, name-order, name-join). contacts, picture: rendered content or none.
#let header(style, person, contacts: none, picture: none, icon-style: none) = {
  let rows = (
    name: name-row(style, person),
    positions: positions-row(style, person.at("positions", default: none)),
    address: address-row(style, person.at("address", default: none), icon-style),
    contacts: contacts,
  )
  let body = text-block(style, rows)
  let layout = if picture == none { "no-picture" } else { style.layout }
  (layouts.at(layout))(style, body, picture)
  if style.space-below != 0pt { v(style.space-below) }
}
