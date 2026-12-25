// Layering and inheritance, then conversion to Typst values.
//
// Order of application, from weakest to strongest:
//
//   1. [text] from the defaults, then [text] from the user's file. This is the
//      base of every text part.
//   2. The defaults layer: each table, with [entry] applied under the three
//      entry types and [resume.…]/[cover-letter.…] applied over the general
//      tables.
//   3. The user's layer, expanded the same way.
//
// So the user's layer always wins over the defaults, even when the default is
// more specific: a user's [entry.title] beats a default [project-entry.title].
// [text] is the one exception: it is a base, not a layer, so a user's [text]
// does not override what default parts deliberately set (such as the 32pt
// name). Arrays are replaced whole.

#import "schema.typ": documents, entry-kinds, schema
#import "parse.typ": (
  parse-color, parse-font-family, parse-font-weight, parse-length, parse-length-like,
  parse-ratio, parse-stroke,
)

/// Deep merge: tables merge key by key, everything else is replaced.
#let merge(base, over) = {
  let result = base
  for (key, value) in over {
    if type(value) == dictionary and type(result.at(key, default: none)) == dictionary {
      result.insert(key, merge(result.at(key), value))
    } else {
      result.insert(key, value)
    }
  }
  result
}

/// One layer as seen by one document, with entry inheritance applied.
#let expand-layer(layer, document) = {
  let general = layer
  for doc in documents { let _ = general.remove(doc, default: none) }
  let expanded = merge(general, layer.at(document, default: (:)))
  let shared = expanded.at("entry", default: (:))
  for kind in entry-kinds {
    expanded.insert(kind, merge(shared, expanded.at(kind, default: (:))))
  }
  expanded
}

// ── Conversion to Typst values ──────────────────────────────────────────────

#let convert-leaf(value, node, colors, fonts) = {
  let kind = node.kind
  if kind == "length" { parse-length-like(value) } else if kind == "color" {
    parse-color(value, colors)
  } else if kind == "stroke" { parse-stroke(value, colors) } else if kind == "ratio" {
    parse-ratio(value)
  } else if kind == "font-family" { parse-font-family(value, fonts) } else if kind == "font-weight" {
    parse-font-weight(value)
  } else if kind == "hyphenate" {
    if value == "auto" { auto } else { value }
  } else if kind == "icon" {
    if value == "none" { none } else { value }
  } else {
    value
  }
}

#let convert(value, node, colors, fonts) = {
  if node.kind == "table" {
    let result = (:)
    for (key, child) in value {
      result.insert(key, convert(child, node.keys.at(key), colors, fonts))
    }
    result
  } else if node.kind == "map" {
    let result = (:)
    for (key, child) in value {
      result.insert(key, convert-leaf(child, node.value, colors, fonts))
    }
    result
  } else {
    convert-leaf(value, node, colors, fonts)
  }
}

/// Puts the text base under every text part of a raw tree.
#let apply-text-base(tree, node, base) = {
  let result = if node.at("text", default: false) { merge(base, tree) } else { tree }
  for (key, child) in node.at("keys", default: (:)) {
    if child.kind == "table" and key in result and type(result.at(key)) == dictionary {
      result.insert(key, apply-text-base(result.at(key), child, base))
    }
  }
  result
}

/// Resolves the raw configuration for one document.
/// Returns a tree of Typst values mirroring the components in the schema.
#let resolve(defaults, user, document) = {
  let default-layer = expand-layer(defaults, document)
  let user-layer = expand-layer(user, document)
  let tree = merge(default-layer, user-layer)

  let colors = tree.at("colors", default: (:))
  let fonts = tree.at("fonts", default: (:))
  let base = tree.at("text", default: (:))

  let components = schema.keys
  for key in ("colors", "fonts", ..documents) { let _ = components.remove(key) }
  let raw = (:)
  for (key, node) in components {
    raw.insert(key, tree.at(key, default: (:)))
  }
  raw = apply-text-base(raw, (keys: components), base)

  let resolved = convert(raw, (kind: "table", keys: components), colors, fonts)
  resolved.insert("colors", colors.keys().map(name => (name, parse-color(name, colors))).to-dict())
  resolved
}
