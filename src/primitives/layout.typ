// Layout building blocks. Text stays in reading order: left before right.

#let vertical = (top: top, middle: horizon, bottom: bottom)
#let horizontal = (left: left, center: center, right: right)

/// One line with `left-body` at the start and `right-body` at the end.
/// Right content wraps to the end of the line when it does not fit.
#let split-row(left-body, right-body) = block(width: 100%, {
  left-body
  if right-body != none {
    box(width: 1fr, align(right, right-body))
  }
})

/// Three equal slots: start, center, end.
#let three-slots(left-body, center-body, right-body) = grid(
  columns: (1fr, 1fr, 1fr),
  align(left, left-body), align(center, center-body), align(right, right-body),
)

/// Stacks blocks with a fixed gap between them.
#let stack-blocks(items, spacing) = {
  for (index, item) in items.enumerate() {
    block(above: if index == 0 { 0pt } else { spacing }, below: 0pt, width: 100%, item)
  }
}
