// Styled text: applies one resolved text style (the eight text keys).

/// The arguments for `text` or `set text` from a resolved text style.
#let text-args(style) = (
  font: style.font-family,
  weight: style.font-weight,
  style: style.font-style,
  stretch: style.font-stretch,
  size: style.size,
  fill: style.color,
  tracking: style.letter-spacing,
)

#let apply-case(style, body) = {
  let case = style.letter-case
  if case == "small-caps" { smallcaps(body) } else if case == "uppercase" { upper(body) } else { body }
}

/// Shows `body` in the given resolved text style.
#let styled(style, body) = text(..text-args(style), apply-case(style, body))
