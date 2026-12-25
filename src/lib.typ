// dope-cv: public API. Exports `setup` only.

#import "config/schema.typ": schema
#import "config/validate.typ": validate-labels, validate-language, validate-personal, validate-style
#import "config/resolve.typ": merge, resolve
#import "content/languages.typ": label-names, languages, legacy-codes
#import "content/contacts.typ": contact-types

// The package's defaults are the template's styling file: one source of truth.
#let defaults = toml("../template/dope-cv.toml")

/// Validates and resolves everything, for both documents.
#let prepare(style, language, personal, labels) = {
  validate-language(language, languages, legacy-codes)
  validate-labels(labels, label-names)
  validate-personal(personal, contact-types.keys())
  if type(style) != dictionary {
    panic("cv.typ: `style` must be toml(\"dope-cv.toml\"), the result of reading your styling file.")
  }
  let colors = defaults.at("colors", default: (:)) + style.at("colors", default: (:))
  validate-style(defaults, schema, colors)
  validate-style(style, schema, colors)
  (
    resume: resolve(defaults, style, "resume"),
    cover-letter: resolve(defaults, style, "cover-letter"),
  )
}

#let setup(
  style: (:),
  language: "en",
  personal: (:),
  labels: (:),
  metadata: (:),
  date: auto,
  footer: auto,
  signature: auto,
) = {
  let resolved = prepare(style, language, personal, labels)
  (resolved: resolved)
}
