// The shape of dope-cv.toml: every allowed key, its type, and allowed values.
// Defaults are not stored here; they live in template/dope-cv.toml.
//
// A node is either a table (kind: "table") whose `keys` are nodes, an open
// map (kind: "map") whose keys are free and whose values share one node, or a
// leaf describing one value.

// ── Leaf constructors ───────────────────────────────────────────────────────

#let length(allow-auto: false, allow-none: false, allow-ratio: false, allow-fraction: false) = (
  kind: "length",
  allow-auto: allow-auto,
  allow-none: allow-none,
  allow-ratio: allow-ratio,
  allow-fraction: allow-fraction,
)
/// A grid track width: "auto", a length, a percentage, or a fraction.
#let track = length(allow-auto: true, allow-ratio: true, allow-fraction: true)
#let color(allow-none: false) = (kind: "color", allow-none: allow-none)
#let stroke = (kind: "stroke")
#let choice(..values) = (kind: "choice", values: values.pos())
#let boolean = (kind: "bool")
#let integer(min: 1) = (kind: "int", min: min)
#let string = (kind: "string")
#let ratio = (kind: "ratio")
#let hyphenate = (kind: "hyphenate")
#let font-family = (kind: "font-family")
#let font-weight = (kind: "font-weight")
#let icon(allow-none: false) = (kind: "icon", allow-none: allow-none)
/// An array of distinct names, each from `values`. Leaving a name out hides it.
#let order(..values) = (kind: "order", values: values.pos())
/// An array of [left, right] pairs, each name from `values` or "none".
#let rows(..values) = (kind: "rows", values: values.pos())
#let map(value) = (kind: "map", value: value)

#let alignment = choice("left", "center", "right")
#let vertical-alignment = choice("top", "middle", "bottom")

// ── Tables ──────────────────────────────────────────────────────────────────

#let table(..keys) = (kind: "table", text: false, keys: keys.named())

/// The eight keys every text part accepts.
#let text-keys = (
  font-family: font-family,
  font-weight: font-weight,
  font-style: choice("normal", "italic", "oblique"),
  font-stretch: ratio,
  size: length(),
  color: color(),
  letter-spacing: length(),
  letter-case: choice("normal", "small-caps", "uppercase"),
)

/// A table holding one styled piece of text: the text keys plus `extra`.
#let text-part(..extra) = (kind: "table", text: true, keys: text-keys + extra.named())

#let icon-part(..extra) = table(
  color: color(),
  size: length(allow-auto: true),
  gap: length(),
  ..extra,
)

// ── Components ──────────────────────────────────────────────────────────────

#let entry-part-names = ("title", "location", "date", "description")
#let entry-kinds = ("experience-entry", "education-entry", "project-entry")

#let entry = table(
  layout: choice("two-line", "single-line", "date-column"),
  rows: rows(..entry-part-names),
  separator: string,
  date-column-width: track,
  column-gutter: length(),
  row-spacing: length(),
  space-above: length(),
  space-below: length(),
  keep-together: boolean,
  title: text-part(),
  location: text-part(),
  date: text-part(),
  description: text-part(),
  body: text-part(leading: length(), space-above: length(), paragraph-spacing: length()),
  bullet: text-part(marker: string, indent: length(), body-indent: length()),
)

#let header-rows = ("name", "positions", "address", "contacts")
#let footer-slots = ("date", "name", "document", "name-and-document", "page-number", "none")
#let certificate-parts = ("name", "issuer", "date", "credential-id", "description")
#let recipient-parts = ("recipient-name", "recipient-organization", "recipient-address")

/// Everything except [colors], [fonts] and the per-document tables.
#let components = (
  text: (kind: "table", text: true, keys: text-keys),
  page: table(
    paper: string,
    background: color(allow-none: true),
    columns: integer(min: 1),
    column-gap: length(allow-ratio: true),
    footer-reserve: length(),
    footer-descent: length(allow-ratio: true),
    margin: table(top: length(), bottom: length(), left: length(), right: length()),
  ),
  paragraph: table(
    spacing: length(),
    leading: length(),
    justify: boolean,
    hyphenate: hyphenate,
    first-line-indent: length(),
  ),
  header: table(
    layout: choice("picture-right", "picture-left", "picture-top", "no-picture"),
    alignment: alignment,
    vertical-alignment: vertical-alignment,
    order: order(..header-rows),
    gutter: length(),
    text-column-width: track,
    picture-column-width: track,
    height: length(allow-auto: true),
    name-separator: string,
    name-space-below: length(),
    row-spacing: length(),
    space-below: length(),
    first-name: text-part(),
    last-name: text-part(),
    positions: text-part(separator: string),
    address: text-part(show-icon: boolean, icon: icon()),
    contacts: text-part(
      separator: string,
      separator-spacing: length(),
      item-height: length(allow-auto: true),
    ),
    contact-icon: icon-part(visible: boolean, by-type: map(icon())),
    picture: table(
      size: length(),
      shape: choice("circle", "rounded", "square"),
      corner-radius: length(),
      border: stroke,
      alignment: alignment,
      vertical-alignment: vertical-alignment,
    ),
  ),
  section-heading: table(
    layout: choice("rule-after", "rule-below", "underline", "boxed", "plain", "centered-rules"),
    alignment: alignment,
    space-above: length(),
    space-below: length(),
    keep-with-next: boolean,
    box-fill: color(allow-none: true),
    box-inset: length(),
    box-radius: length(),
    title: text-part(),
    rule: table(
      thickness: length(),
      color: color(),
      length: length(allow-auto: true, allow-ratio: true),
      gap: length(allow-auto: true),
      offset: length(),
    ),
    icon: icon-part(name: icon(allow-none: true)),
  ),
  entry: entry,
  experience-entry: entry,
  education-entry: entry,
  project-entry: entry,
  certificates: table(
    layout: choice("list", "compact", "grid"),
    order: order(..certificate-parts),
    separator: string,
    date-range-separator: string,
    columns: integer(min: 1),
    gutter: length(),
    card-fill: color(allow-none: true),
    card-border: stroke,
    card-inset: length(),
    card-radius: length(),
    item-spacing: length(),
    space-above: length(),
    space-below: length(),
    name: text-part(),
    issuer: text-part(),
    date: text-part(),
    credential-id: text-part(),
    description: text-part(),
    icon: icon-part(name: icon(allow-none: true)),
  ),
  skills: table(
    layout: choice("rows", "grid", "tags"),
    category-width: track,
    items-width: track,
    columns: integer(min: 1),
    gutter: length(),
    row-spacing: length(),
    space-above: length(),
    space-below: length(),
    tag-fill: color(allow-none: true),
    tag-border: stroke,
    tag-inset: length(),
    tag-radius: length(),
    tag-spacing: length(),
    category: text-part(hyphenate: boolean),
    item: text-part(),
    highlighted-item: text-part(),
    separator: text-part(symbol: string),
  ),
  footer: table(
    visible: boolean,
    name-separator: string,
    page-number-format: string,
    left: text-part(content: choice(..footer-slots)),
    center: text-part(content: choice(..footer-slots)),
    right: text-part(content: choice(..footer-slots)),
  ),
  letter: table(
    recipient-layout: choice("date-right", "date-above", "date-below"),
    recipient-order: order(..recipient-parts),
    recipient-space-above: length(),
    recipient-space-below: length(),
    opening-order: order("subject", "salutation"),
    opening-paragraph-spacing: length(),
    ending-order: order("closing", "signature", "attachment-note"),
    recipient-name: text-part(),
    recipient-organization: text-part(),
    recipient-address: text-part(leading: length(), space-above: length(), space-below: length()),
    date: text-part(),
    subject: text-part(alignment: alignment, underline: stroke, underline-offset: length()),
    salutation: text-part(alignment: alignment, space-above: length(), space-below: length()),
    body: text-part(paragraph-spacing: length()),
    closing: text-part(alignment: alignment, space-above: length()),
    signature: text-part(alignment: alignment, image-width: length()),
    credentials: text-part(separator: string),
    attachment-note: text-part(alignment: alignment, vertical-alignment: choice("top", "bottom")),
  ),
)

#let documents = ("resume", "cover-letter")

/// The whole file.
#let schema = (
  kind: "table",
  text: false,
  keys: (
    colors: map((kind: "color-definition")),
    fonts: map(font-family),
    ..components,
    resume: (kind: "table", text: false, keys: components),
    cover-letter: (kind: "table", text: false, keys: components),
  ),
)

/// Every key path of the schema, as dotted strings, for coverage tests.
/// Open maps contribute their own path only; per-document tables are skipped
/// because they mirror the top level.
#let key-paths(node: schema, prefix: "") = {
  let paths = ()
  for (key, child) in node.keys {
    let path = if prefix == "" { key } else { prefix + "." + key }
    if prefix == "" and key in documents { continue }
    if child.kind == "table" {
      paths.push(path)
      paths += key-paths(node: child, prefix: path)
    } else {
      paths.push(path)
    }
  }
  paths
}
