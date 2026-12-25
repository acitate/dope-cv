// Helpers for optional content: "missing" means none, "", [], or ().

#let is-empty(value) = value == none or value == "" or value == [] or value == ()

#let present(value) = not is-empty(value)

/// Joins only the present items with `separator`; none if nothing is left.
#let join-present(items, separator) = {
  let kept = items.filter(present)
  if kept.len() == 0 { none } else { kept.join(separator) }
}

/// Renders the parts named in `order`, in that order, skipping names whose
/// content is missing. `parts` maps names to content.
#let ordered-parts(order, parts) = order.map(name => parts.at(name, default: none)).filter(present)

/// Fills {name}-style placeholders in a label. Values may be text or content.
#let fill-placeholders(label, values) = {
  if type(label) != str { return label }
  let pieces = (label,)
  for (key, value) in values {
    let marker = "{" + key + "}"
    pieces = pieces
      .map(piece => if type(piece) == str and piece.contains(marker) {
        piece.split(marker).intersperse(value)
      } else { (piece,) })
      .flatten()
  }
  pieces.filter(piece => piece != "").join()
}
