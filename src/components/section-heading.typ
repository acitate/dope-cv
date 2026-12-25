// Section headings: the look of `= Title`.

#import "../primitives/text.typ": styled, text-args
#import "../primitives/layout.typ": horizontal
#import "../primitives/graphics.typ": icon, rule

#let title-content(style, body) = {
  let title = styled(style.title, body)
  let symbol = style.icon
  if symbol.name == none { return title }
  let size = if symbol.size == auto { style.title.size } else { symbol.size }
  box(icon(symbol.name, color: symbol.color, size: size)) + h(symbol.gap) + title
}

#let gap(style) = {
  if style.rule.gap == auto { text(..text-args(style.title), " ") } else { h(style.rule.gap) }
}

#let line-of(style, length: auto) = rule(style.rule.thickness, style.rule.color, length: length)

/// A rule that fills the rest of the line, lifted by `offset`.
#let trailing-rule(style) = {
  let length = style.rule.length
  let body = move(dy: -style.rule.offset, line-of(style))
  if length == auto { box(width: 1fr, body) } else { box(width: length, body) }
}

/// One function per layout. Each receives the resolved style and the title.
#let layouts = (
  rule-after: (style, body) => align(left, title-content(style, body) + gap(style) + trailing-rule(style)),
  rule-below: (style, body) => {
    align(horizontal.at(style.alignment), title-content(style, body))
    // "auto" puts the rule right under the title's line box.
    let space = if style.rule.gap == auto { 0pt } else { style.rule.gap }
    block(above: space, below: 0pt, line-of(style, length: style.rule.length))
  },
  underline: (style, body) => align(
    horizontal.at(style.alignment),
    underline(
      stroke: style.rule.thickness + style.rule.color,
      offset: if style.rule.gap == auto { auto } else { style.rule.gap },
      evade: false,
      title-content(style, body),
    ),
  ),
  boxed: (style, body) => block(
    width: 100%,
    fill: style.box-fill,
    inset: style.box-inset,
    radius: style.box-radius,
    stroke: style.rule.thickness + style.rule.color,
    align(horizontal.at(style.alignment), title-content(style, body)),
  ),
  plain: (style, body) => align(horizontal.at(style.alignment), title-content(style, body)),
  centered-rules: (style, body) => grid(
    columns: (1fr, auto, 1fr),
    align: horizon,
    line-of(style), gap(style) + title-content(style, body) + gap(style), line-of(style),
  ),
)

/// style: resolved [section-heading]; body: the heading's text.
#let section-heading(style, body) = block(
  above: style.space-above,
  below: style.space-below,
  sticky: style.keep-with-next,
  width: 100%,
  (layouts.at(style.layout))(style, body),
)
