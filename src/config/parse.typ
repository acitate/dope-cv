// Explicit parsers from TOML strings to Typst values. No `eval`.
//
// Each `check-*` function returns `none` when the value is acceptable and a
// short "Expected …" sentence when it is not; `validate.typ` turns that into a
// full message. Each `parse-*` function assumes a value that passed its check.

#let length-pattern = regex("^(-?[0-9]+(?:\.[0-9]+)?)(pt|mm|cm|in|em)$")
#let ratio-pattern = regex("^(-?[0-9]+(?:\.[0-9]+)?)%$")
#let fraction-pattern = regex("^([0-9]+(?:\.[0-9]+)?)fr$")
#let hex-pattern = regex("^#([0-9a-fA-F]{3}|[0-9a-fA-F]{4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")

#let weight-names = (
  thin: 100, extralight: 200, light: 300, regular: 400, medium: 500,
  semibold: 600, bold: 700, extrabold: 800, black: 900,
)

#let units = (pt: 1pt, mm: 1mm, cm: 1cm, "in": 1in, em: 1em)

/// Shows a TOML value the way the user wrote it, for error messages.
#let show-value(value) = {
  if type(value) == str {
    "\"" + value + "\""
  } else if type(value) == array {
    "[" + value.map(show-value).join(", ") + "]"
  } else if type(value) == dictionary {
    "a table"
  } else {
    repr(value)
  }
}

/// Levenshtein distance, used for "did you mean" suggestions.
#let distance(a, b) = {
  let a = a.clusters()
  let b = b.clusters()
  let previous = range(b.len() + 1)
  for i in range(a.len()) {
    let current = (i + 1,)
    for j in range(b.len()) {
      let cost = if a.at(i) == b.at(j) { 0 } else { 1 }
      current.push(calc.min(
        current.at(j) + 1,
        previous.at(j + 1) + 1,
        previous.at(j) + cost,
      ))
    }
    previous = current
  }
  previous.last()
}

/// The closest candidate within two edits, or none.
#let closest(word, candidates) = {
  let best = none
  let best-distance = 3
  for candidate in candidates {
    let d = distance(word, candidate)
    if d < best-distance {
      best = candidate
      best-distance = d
    }
  }
  best
}

// ── Lengths ─────────────────────────────────────────────────────────────────

#let is-length(value) = type(value) == str and value.match(length-pattern) != none
#let is-ratio(value) = type(value) == str and value.match(ratio-pattern) != none
#let is-fraction(value) = type(value) == str and value.match(fraction-pattern) != none

#let parse-length(value) = {
  let m = value.match(length-pattern)
  float(m.captures.at(0)) * units.at(m.captures.at(1))
}

#let parse-ratio(value) = float(value.match(ratio-pattern).captures.at(0)) / 100 * 100%

#let parse-fraction(value) = float(value.match(fraction-pattern).captures.at(0)) * 1fr

/// spec: (allow-auto, allow-none, allow-ratio, allow-fraction)
#let check-length(value, spec) = {
  if spec.allow-auto and value == "auto" { return none }
  if spec.allow-none and value == "none" { return none }
  if is-length(value) { return none }
  if spec.allow-ratio and is-ratio(value) { return none }
  if spec.allow-fraction and is-fraction(value) { return none }
  let forms = ("a length with a unit, such as \"15mm\"",)
  if spec.allow-ratio { forms.push("a percentage such as \"50%\"") }
  if spec.allow-fraction { forms.push("a fraction such as \"1fr\"") }
  if spec.allow-auto { forms.push("\"auto\"") }
  if spec.allow-none { forms.push("\"none\"") }
  let hint = if type(value) in (int, float) {
    " Write it as a string with a unit, such as \"" + str(value) + "pt\"."
  } else { "" }
  "Expected " + forms.join(", ", last: " or ") + "." + hint
}

#let parse-length-like(value) = {
  if value == "auto" { auto } else if value == "none" { none } else if is-length(value) {
    parse-length(value)
  } else if is-ratio(value) { parse-ratio(value) } else { parse-fraction(value) }
}

// ── Colors ──────────────────────────────────────────────────────────────────

/// colors: the merged [colors] table (raw strings).
#let check-color(value, colors, allow-none: false) = {
  if allow-none and value == "none" { return none }
  if type(value) == str and (value.match(hex-pattern) != none or value in colors) {
    return none
  }
  let names = colors.keys()
  let base = (
    "Expected a hex color such as \"#262F99\""
      + if names.len() > 0 { " or a name from [colors]: " + names.join(", ") } else { "" }
      + if allow-none { ", or \"none\"" } else { "" }
      + "."
  )
  if type(value) == str and not value.starts-with("#") {
    let suggestion = closest(value, names)
    if suggestion != none { base += " Did you mean \"" + suggestion + "\"?" } else {
      base += " To use a new name, add it to [colors] first."
    }
  }
  base
}

/// Resolves a color value to a Typst color, following names in [colors].
#let parse-color(value, colors, depth: 0) = {
  if value == "none" { return none }
  if value.starts-with("#") { return rgb(value) }
  assert(depth < 16, message: "dope-cv.toml: [colors] names refer to each other in a loop at \"" + value + "\".")
  parse-color(colors.at(value), colors, depth: depth + 1)
}

// ── Strokes ─────────────────────────────────────────────────────────────────

/// A stroke is "none", "<length>", "<color>", or "<length> <color>".
#let check-stroke(value, colors) = {
  let expected = "Expected \"none\" or a stroke such as \"0.5pt\", \"1pt accent\", or \"1pt #333333\"."
  if value == "none" { return none }
  if type(value) != str { return expected }
  let parts = value.split(" ").filter(p => p != "")
  if parts.len() == 0 or parts.len() > 2 { return expected }
  for part in parts {
    if not is-length(part) and check-color(part, colors) != none { return expected }
  }
  none
}

#let parse-stroke(value, colors) = {
  if value == "none" { return none }
  let thickness = auto
  let paint = auto
  for part in value.split(" ").filter(p => p != "") {
    if is-length(part) { thickness = parse-length(part) } else { paint = parse-color(part, colors) }
  }
  let result = (:)
  if thickness != auto { result.thickness = thickness }
  if paint != auto { result.paint = paint }
  stroke(result)
}

// ── Fonts ───────────────────────────────────────────────────────────────────

#let check-font-family(value) = {
  if type(value) == str and value != "" { return none }
  if type(value) == array and value.len() > 0 and value.all(v => type(v) == str and v != "") {
    return none
  }
  "Expected a font family name such as \"Roboto\", a list such as [\"Roboto\", \"Arial\"], or a name from [fonts]."
}

/// Expands [fonts] role names into their family lists. Unknown names are
/// treated as real font families.
#let parse-font-family(value, fonts) = {
  let names = if type(value) == str { (value,) } else { value }
  let families = ()
  for name in names {
    if name in fonts {
      let role = fonts.at(name)
      families += if type(role) == str { (role,) } else { role }
    } else {
      families.push(name)
    }
  }
  families
}

#let check-font-weight(value) = {
  if type(value) == str and value in weight-names { return none }
  if type(value) == int and value >= 100 and value <= 900 { return none }
  "Expected one of: " + weight-names.keys().join(", ") + ", or a number from 100 to 900."
}

#let parse-font-weight(value) = if type(value) == int { value } else { weight-names.at(value) }
