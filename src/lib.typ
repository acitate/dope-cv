// dope-cv: public API. Exports `setup` only.
//
// setup validates the user's styling and personal details, resolves the
// styling for each document, and returns the documents and components already
// bound to them. Only config/ sees raw TOML; everything below receives
// resolved Typst values.

#import "config/schema.typ": schema
#import "config/validate.typ": (
  validate-labels, validate-language, validate-metadata, validate-personal, validate-style,
)
#import "config/resolve.typ": resolve
#import "content/languages.typ": format-date, full-name, label-names, languages, legacy-codes
#import "content/contacts.typ": contact-types, normalize-contacts
#import "content/metadata.typ": default-description
#import "components/entry.typ": entry
#import "components/certificates.typ": certificates
#import "components/skills.typ": skills
#import "components/letter.typ": letter-opening, recipient
#import "documents/resume.typ": resume
#import "documents/cover-letter.typ": cover-letter

// The package's defaults are the template's styling file: one source of truth.
#let defaults = toml("../template/dope-cv.toml")

/// Validates and resolves the styling for both documents.
#let resolve-style(style) = {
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

/// Builds your documents and components.
///
/// - style (dictionary): toml("dope-cv.toml").
/// - language (str): en, de, el, es, fr, it, ja, nl, pt, ru, sv, or zh.
/// - personal (dictionary): first-name and last-name (required); positions,
///   address, picture, contacts, credentials, signature-image (optional).
/// - labels (dictionary): overrides for single words, such as (resume: "CV").
/// - metadata (dictionary): PDF title, author, description, keywords.
/// - date (auto, datetime, str): the date in the footer and letter; today by default.
/// - footer (auto, content): replaces the footer's content.
/// - signature (auto, content): replaces the cover letter's signature block.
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
  validate-language(language, languages, legacy-codes)
  validate-labels(labels, label-names)
  validate-personal(personal, contact-types.keys())
  validate-metadata(metadata)
  let config = resolve-style(style)

  let lang = languages.at(language)
  let words = lang.labels + labels
  let name = full-name(personal.first-name, personal.last-name, language)
  let person = (
    personal
      + (
        name-order: lang.name-order,
        name-join: lang.name-join,
        full-name: name,
      )
  )
  let contact-items = normalize-contacts(personal.at("contacts", default: (:)), name)
  let shown-date = format-date(if date == auto { datetime.today() } else { date }, language)

  let info(document) = {
    let title = metadata.at("title", default: words.at(document))
    (
      language: language,
      title: title,
      author: metadata.at("author", default: name),
      description: metadata.at("description", default: default-description(words.at(document), name)),
      keywords: metadata.at("keywords", default: ()),
      date: shown-date,
      name: name,
      document: words.at(document),
    )
  }

  // Content components use the resume's styling: they cannot know which
  // document includes them. Letter parts use the cover letter's styling.
  let body-style = config.resume
  let letter-style = config.cover-letter.letter
  (
    resume: resume.with(config.resume, person, contact-items, info("resume"), footer),
    cover-letter: cover-letter.with(
      config.cover-letter,
      person,
      contact-items,
      info("cover-letter"),
      footer,
      words,
      signature,
    ),
    experience-entry: entry.with(body-style.experience-entry),
    education-entry: entry.with(body-style.education-entry),
    project-entry: entry.with(body-style.project-entry),
    certificates: (..certs) => certificates(body-style.certificates, certs.pos()),
    skills: categories => skills(body-style.skills, categories),
    recipient: recipient.with(letter-style, date: shown-date),
    letter-opening: letter-opening.with(letter-style, words),
  )
}
