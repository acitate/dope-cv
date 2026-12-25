// The contact line: icons, texts, links, and separators.

#import "../primitives/text.typ": apply-case, styled, text-args
#import "../primitives/graphics.typ": icon, icon-label

/// style: (contacts: resolved [header.contacts], icon: resolved [header.contact-icon]).
/// items: normalized contacts, each (type, text, link, icon).
#let contacts(style, items) = {
  if items.len() == 0 { return none }
  let part = style.contacts
  let icons = style.icon
  let rendered = items.map(item => {
    let name = if item.icon != none { item.icon } else { icons.by-type.at(item.type, default: none) }
    let symbol = if icons.visible and name != none {
      icon(name, color: icons.color, size: icons.size)
    } else { none }
    let label = if item.link != none { link(item.link, item.text) } else { item.text }
    icon-label(symbol, label, icons.gap)
  })
  // A visible separator is boxed, so a line never starts with it.
  let separator = if part.separator == "" { h(2 * part.separator-spacing) } else {
    box(h(part.separator-spacing) + styled(part, part.separator) + h(part.separator-spacing))
  }
  set text(..text-args(part))
  set box(height: part.item-height)
  apply-case(part, rendered.join(separator))
}
