// Error reporting. Every message names the file, the full key path, the value
// received, and what was expected, so a non-programmer can fix it.

#import "parse.typ": (
  check-color, check-font-family, check-font-weight, check-length, check-stroke,
  closest, hex-pattern, is-ratio, show-value,
)

#let style-file = "dope-cv.toml"
#let typst-file = "cv.typ"

/// Keys that look like personal details or wording, which belong in Typst.
#let personal-keys = (
  "personal", "first-name", "last-name", "firstname", "lastname", "full-name",
  "positions", "position", "email", "phone", "address", "github", "linkedin",
  "website", "contacts", "picture", "photo", "image", "birth", "credentials",
  "signature-image",
)
#let wording-keys = ("labels", "label", "language", "lang", "translations", "metadata", "keywords", "description")
#let path-like-keys = ("path", "file", "picture-path", "image-path", "photo-path")

#let fail(message) = panic(style-file + ": " + message)

#let show-path(path) = "`" + path + "`"

#let value-error(path, value, expected) = fail(
  show-path(path) + " is " + show-value(value) + ". " + expected,
)

#let unknown-key(path, key, allowed) = {
  let full = if path == "" { key } else { path + "." + key }
  if key in personal-keys {
    fail(
      show-path(full) + " looks like a personal detail. Personal details belong in "
        + typst-file + ", in setup(personal: (...)), not in " + style-file + ".",
    )
  }
  if key in wording-keys {
    fail(
      show-path(full) + " looks like wording or document information. It belongs in "
        + typst-file + ", as an argument of setup(...), not in " + style-file + ".",
    )
  }
  if key in path-like-keys {
    fail(
      show-path(full) + " looks like a file path. " + style-file
        + " cannot load files; pass image(\"...\") in " + typst-file + " instead.",
    )
  }
  let suggestion = closest(key, allowed)
  let hint = if suggestion != none {
    " Did you mean " + show-path(suggestion) + "?"
  } else if path == "" {
    " Top-level sections are: " + allowed.map(k => "[" + k + "]").join(", ") + "."
  } else {
    " Settings allowed in [" + path + "]: " + allowed.join(", ") + "."
  }
  fail("unknown setting " + show-path(full) + "." + hint)
}

#let check-leaf(value, node, path, colors) = {
  let kind = node.kind
  if kind == "length" {
    let problem = check-length(value, node)
    if problem != none { value-error(path, value, problem) }
  } else if kind == "color" {
    let problem = check-color(value, colors, allow-none: node.allow-none)
    if problem != none { value-error(path, value, problem) }
  } else if kind == "color-definition" {
    // A [colors] entry: a hex color, or another name from [colors].
    let others = colors.keys().filter(k => k != path.split(".").last())
    let problem = check-color(value, others.map(k => (k, none)).to-dict())
    if problem != none { value-error(path, value, problem) }
  } else if kind == "stroke" {
    let problem = check-stroke(value, colors)
    if problem != none { value-error(path, value, problem) }
  } else if kind == "choice" {
    if value not in node.values {
      let hint = if type(value) == str {
        let suggestion = closest(value, node.values)
        if suggestion != none { " Did you mean \"" + suggestion + "\"?" } else { "" }
      } else { "" }
      value-error(path, value, "Expected one of: " + node.values.join(", ") + "." + hint)
    }
  } else if kind == "bool" {
    if type(value) != bool {
      value-error(path, value, "Expected true or false, without quotes.")
    }
  } else if kind == "int" {
    if type(value) != int or value < node.min {
      value-error(path, value, "Expected a whole number of at least " + str(node.min) + ", without quotes.")
    }
  } else if kind == "string" {
    if type(value) != str {
      value-error(path, value, "Expected text in quotes, such as \", \".")
    }
  } else if kind == "ratio" {
    if not is-ratio(value) {
      value-error(path, value, "Expected a percentage such as \"100%\".")
    }
  } else if kind == "hyphenate" {
    if value != "auto" and type(value) != bool {
      value-error(path, value, "Expected \"auto\", true, or false.")
    }
  } else if kind == "font-family" {
    let problem = check-font-family(value)
    if problem != none { value-error(path, value, problem) }
  } else if kind == "font-weight" {
    let problem = check-font-weight(value)
    if problem != none { value-error(path, value, problem) }
  } else if kind == "icon" {
    let ok = type(value) == str and value != "" and (node.allow-none or value != "none")
    if not ok {
      value-error(
        path,
        value,
        "Expected a Font Awesome icon name such as \"github\" (see fontawesome.com/search)"
          + if node.allow-none { ", or \"none\"." } else { "." },
      )
    }
  } else if kind == "order" {
    if type(value) != array {
      value-error(path, value, "Expected a list such as [\"" + node.values.slice(0, 2).join("\", \"") + "\"].")
    }
    let seen = ()
    for item in value {
      if item not in node.values {
        let suggestion = if type(item) == str { closest(item, node.values) } else { none }
        fail(
          show-path(path) + " contains " + show-value(item) + ". Expected names from: "
            + node.values.join(", ") + "."
            + if suggestion != none { " Did you mean \"" + suggestion + "\"?" } else { "" },
        )
      }
      if item in seen {
        fail(show-path(path) + " lists \"" + item + "\" twice. Each name may appear once.")
      }
      seen.push(item)
    }
  } else if kind == "rows" {
    let expected = (
      "Expected a list of [left, right] pairs such as [[\"title\", \"location\"]], using: "
        + node.values.join(", ") + ", none."
    )
    if type(value) != array { value-error(path, value, expected) }
    for row in value {
      if type(row) != array or row.len() != 2 { value-error(path, value, expected) }
      for item in row {
        if item != "none" and item not in node.values {
          fail(show-path(path) + " contains " + show-value(item) + ". " + expected)
        }
      }
    }
  } else {
    panic("dope-cv internal error: unknown schema kind " + kind)
  }
}

/// Walks a TOML value against a schema node. Panics on the first problem.
#let check-node(value, node, path, colors) = {
  if node.kind == "table" {
    if type(value) != dictionary {
      let hint = if node.text and type(value) == str {
        (
          " Write it as a table: [" + path + "] followed by settings such as size = \"11pt\"."
            + " If this is your name or other content, it belongs in " + typst-file + "."
        )
      } else {
        " Write it as a table: [" + path + "]."
      }
      value-error(path, value, "Expected a table of settings." + hint)
    }
    let allowed = node.keys.keys()
    for (key, child) in value {
      if key not in node.keys { unknown-key(path, key, allowed) }
      let child-path = if path == "" { key } else { path + "." + key }
      check-node(child, node.keys.at(key), child-path, colors)
    }
  } else if node.kind == "map" {
    if type(value) != dictionary {
      value-error(path, value, "Expected a table: [" + path + "] followed by name = value lines.")
    }
    for (key, child) in value {
      check-node(child, node.value, path + "." + key, colors)
    }
  } else {
    check-leaf(value, node, path, colors)
  }
}

/// Validates one TOML layer. `colors` is the merged [colors] table of all
/// layers, so a user's file may use colors defined by the defaults.
#let validate-style(style, schema, colors) = {
  if type(style) != dictionary {
    panic(
      typst-file + ": `style` must be the result of toml(\"dope-cv.toml\"), got "
        + str(type(style)) + ".",
    )
  }
  check-node(style, schema, "", colors)
}

// ── Typst-side input ────────────────────────────────────────────────────────

#let typst-fail(message) = panic(typst-file + ": " + message)

/// languages: dictionary of known languages; legacy: old code → new code.
#let validate-language(language, languages, legacy) = {
  if type(language) != str { typst-fail("`language` must be a code in quotes, such as \"en\".") }
  if language in languages { return }
  let hint = if language in legacy {
    " The code for this language is now \"" + legacy.at(language) + "\"."
  } else {
    let suggestion = closest(language, languages.keys())
    if suggestion != none { " Did you mean \"" + suggestion + "\"?" } else {
      " To add a language, pass setup(labels: (...)) with every label, or see the README."
    }
  }
  typst-fail(
    "`language` is \"" + language + "\". Expected one of: "
      + languages.keys().sorted().join(", ") + "." + hint,
  )
}

#let validate-labels(labels, known) = {
  if type(labels) != dictionary {
    typst-fail("`labels` must be a dictionary such as (resume: \"CV\").")
  }
  for (key, value) in labels {
    if key not in known {
      let suggestion = closest(key, known)
      typst-fail(
        "unknown label `labels." + key + "`."
          + if suggestion != none { " Did you mean `" + suggestion + "`?" } else {
            " Known labels: " + known.join(", ") + "."
          },
      )
    }
    if type(value) not in (str, content) {
      typst-fail("`labels." + key + "` must be text, such as \"Résumé\".")
    }
  }
}

#let text-like = (str, content)

/// Checks the personal details passed to setup.
/// known-contacts: names of contact types with built-in rules.
#let validate-personal(personal, known-contacts) = {
  if type(personal) != dictionary {
    typst-fail("`personal` must be a dictionary such as (first-name: \"Jane\", last-name: \"Doe\").")
  }
  for key in ("first-name", "last-name") {
    if key not in personal or personal.at(key) == none {
      typst-fail("`personal." + key + "` is missing. Add " + key + ": \"...\" to setup(personal: (...)).")
    }
  }
  let allowed = (
    "first-name", "last-name", "positions", "address", "picture", "contacts",
    "credentials", "signature-image",
  )
  for (key, value) in personal {
    if key not in allowed {
      let hint = if key in known-contacts {
        " Contacts go inside contacts: (" + key + ": ...)."
      } else {
        let suggestion = closest(key, allowed)
        if suggestion != none { " Did you mean `" + suggestion + "`?" } else {
          " Allowed: " + allowed.join(", ") + "."
        }
      }
      typst-fail("unknown field `personal." + key + "`." + hint)
    }
    if key in ("first-name", "last-name", "address", "credentials") and type(value) not in text-like {
      typst-fail("`personal." + key + "` must be text in quotes.")
    }
    if key in ("picture", "signature-image") {
      if type(value) == str {
        typst-fail(
          "`personal." + key + "` is the string \"" + value + "\". Write image(\"" + value
            + "\") instead, so Typst finds the file next to " + typst-file + ".",
        )
      }
      if value != none and type(value) != content {
        typst-fail("`personal." + key + "` must be an image, such as image(\"assets/profile.png\").")
      }
    }
    if key == "positions" {
      let ok = type(value) == array and value.all(v => type(v) in text-like)
      if not ok and type(value) not in text-like {
        typst-fail("`personal.positions` must be a list such as (\"Engineer\", \"Developer\").")
      }
    }
  }
  let contacts = personal.at("contacts", default: (:))
  if type(contacts) != dictionary {
    typst-fail("`personal.contacts` must be a dictionary such as (email: \"me@example.com\").")
  }
  for (name, value) in contacts {
    if type(value) == dictionary {
      for field in value.keys() {
        if field not in ("text", "icon", "link") {
          typst-fail(
            "`personal.contacts." + name + "` has an unknown field `" + field
              + "`. Use text, icon, and link.",
          )
        }
      }
      if "text" not in value {
        typst-fail("`personal.contacts." + name + "` needs a text field, such as (text: \"My channel\", link: \"https://...\").")
      }
    } else if type(value) in text-like {
      if name not in known-contacts {
        let suggestion = closest(name, known-contacts)
        typst-fail(
          "`personal.contacts." + name + "` is not a known contact type."
            + if suggestion != none { " Did you mean `" + suggestion + "`?" } else { "" }
            + " For your own type, write " + name
            + ": (text: \"...\", icon: \"...\", link: \"https://...\").",
        )
      }
    } else if value != none {
      typst-fail("`personal.contacts." + name + "` must be text or (text: ..., icon: ..., link: ...).")
    }
  }
}

#let validate-metadata(metadata) = {
  let allowed = ("title", "author", "description", "keywords")
  if type(metadata) != dictionary {
    typst-fail("`metadata` must be a dictionary such as (keywords: (\"Engineer\",)).")
  }
  for key in metadata.keys() {
    if key not in allowed {
      let suggestion = closest(key, allowed)
      typst-fail(
        "unknown field `metadata." + key + "`."
          + if suggestion != none { " Did you mean `" + suggestion + "`?" } else {
            " Allowed: " + allowed.join(", ") + "."
          },
      )
    }
  }
}
