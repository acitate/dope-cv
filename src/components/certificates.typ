// Certificates: list, compact, or grid of cards.

#import "../primitives/text.typ": styled
#import "../primitives/content.typ": join-present, ordered-parts, present
#import "../primitives/layout.typ": split-row
#import "../primitives/graphics.typ": icon

/// The styled parts of one certificate, keyed by part name.
#let certificate-parts(style, cert) = {
  let field(name) = cert.at(name, default: none)
  let parts = (:)
  for name in ("name", "issuer", "credential-id", "description") {
    parts.insert(name, if present(field(name)) { styled(style.at(name), field(name)) } else { none })
  }
  let dates = join-present((field("date"), field("expires")), style.date-range-separator)
  parts.date = if dates != none { styled(style.date, dates) } else { none }
  if present(field("link")) { parts.name = link(cert.link, parts.name) }
  let symbol-name = if present(field("icon")) { cert.icon } else { style.icon.name }
  if symbol-name != none {
    let size = if style.icon.size == auto { style.name.size } else { style.icon.size }
    parts.name = icon(symbol-name, color: style.icon.color, size: size) + h(style.icon.gap) + parts.name
  }
  parts
}

#let inline-separator(style) = styled(style.issuer, style.separator)

/// One function per layout: (style, list of parts) -> content.
#let layouts = (
  // One row each: inline parts on the left, the date on the right, and the
  // description underneath.
  list: (style, items) => for parts in items {
    let inline = style.order.filter(n => n not in ("date", "description"))
    let right = if "date" in style.order { parts.date } else { none }
    block(above: style.item-spacing, below: style.item-spacing, width: 100%, {
      split-row(join-present(ordered-parts(inline, parts), inline-separator(style)), right)
      if "description" in style.order and present(parts.description) {
        block(above: style.item-spacing / 2, below: 0pt, parts.description)
      }
    })
  },
  // Minimal single lines: every part in order, separated.
  compact: (style, items) => for parts in items {
    block(
      above: style.item-spacing / 2,
      below: style.item-spacing / 2,
      join-present(ordered-parts(style.order, parts), inline-separator(style)),
    )
  },
  // Cards, `columns` per row, each part on its own line.
  grid: (style, items) => grid(
    columns: (1fr,) * calc.min(style.columns, calc.max(items.len(), 1)),
    gutter: style.gutter,
    ..items.map(parts => block(
      width: 100%,
      fill: style.card-fill,
      stroke: style.card-border,
      inset: style.card-inset,
      radius: style.card-radius,
      breakable: false,
      // Narrow cards read better unjustified.
      {
        set par(justify: false)
        ordered-parts(style.order, parts).map(p => block(above: 0pt, below: 0pt, p)).join(v(style.item-spacing / 2))
      },
    ))
  ),
)

/// style: resolved [certificates]. certs: dictionaries with `name` and the
/// optional fields issuer, date, expires, credential-id, link, description, icon.
#let certificates(style, certs) = {
  let items = certs.map(cert => certificate-parts(style, cert))
  block(above: style.space-above, below: style.space-below, width: 100%, (layouts.at(style.layout))(style, items))
}
