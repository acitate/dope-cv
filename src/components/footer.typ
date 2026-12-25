// The page footer: three slots, each showing one item.

#import "../primitives/text.typ": styled
#import "../primitives/layout.typ": three-slots

#let counting-symbols = regex("[1aAiI一壹あいアイ]")

#let page-number(format) = context {
  let both = format.matches(counting-symbols).len() > 1
  counter(page).display(format, both: both)
}

/// info: (date, name, document) as plain text or content.
#let slot(style, part, info) = {
  let kind = part.content
  let body = if kind == "date" { info.date } else if kind == "name" { info.name } else if kind == "document" {
    info.document
  } else if kind == "name-and-document" {
    info.name + style.name-separator + info.document
  } else if kind == "page-number" { page-number(style.page-number-format) } else { none }
  if body == none { none } else { styled(part, body) }
}

/// style: resolved [footer]. info: (date, name, document).
#let footer(style, info) = three-slots(
  slot(style, style.left, info),
  slot(style, style.center, info),
  slot(style, style.right, info),
)
