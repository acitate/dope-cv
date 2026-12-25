// What both documents share: metadata, page, text, paragraphs, headings,
// header, and footer. Written once, used by resume.typ and cover-letter.typ.

#import "../primitives/text.typ": apply-case, text-args
#import "../components/header.typ": header
#import "../components/contacts.typ": contacts
#import "../components/picture.typ": picture
#import "../components/footer.typ": footer
#import "../components/section-heading.typ": section-heading

/// The header with its contacts and picture, for one document's config.
#let document-header(config, person, contact-items) = {
  let style = config.header
  let img = person.at("picture", default: none)
  header(
    style,
    person,
    contacts: contacts((contacts: style.contacts, icon: style.contact-icon), contact-items),
    picture: if img != none { picture(style.picture, img) },
    icon-style: style.contact-icon,
  )
}

/// config: one document's resolved style. info: (language, title, author,
/// description, keywords, date, name, document). custom-footer: content or auto.
#let page-setup(config, info, custom-footer, body) = {
  set document(
    title: info.title,
    author: info.author,
    description: info.description,
    keywords: info.keywords,
  )
  let page-style = config.page
  let shown = config.footer.visible
  set page(
    paper: page-style.paper,
    // "none" keeps Typst's default: white in images, no fill in PDF.
    fill: if page-style.background == none { auto } else { page-style.background },
    columns: page-style.columns,
    margin: (
      top: page-style.margin.top,
      left: page-style.margin.left,
      right: page-style.margin.right,
      bottom: page-style.margin.bottom + if shown { page-style.footer-reserve } else { 0pt },
    ),
    footer: if not shown { none } else if custom-footer != auto { custom-footer } else {
      footer(config.footer, (date: info.date, name: info.name, document: info.document))
    },
    footer-descent: page-style.footer-descent,
  )
  set columns(gutter: page-style.column-gap)
  set text(..text-args(config.text), lang: info.language, hyphenate: config.paragraph.hyphenate)
  set par(
    spacing: config.paragraph.spacing,
    leading: config.paragraph.leading,
    justify: config.paragraph.justify,
    first-line-indent: config.paragraph.first-line-indent,
  )
  set heading(numbering: none, outlined: false)
  // Undo Typst's built-in heading text size and weight, so that "em" in
  // [section-heading] means the base text size, as everywhere else.
  show heading.where(level: 1): it => {
    set text(..text-args(config.text))
    section-heading(config.section-heading, it.body)
  }
  apply-case(config.text, body)
}

/// Puts the header above the columns when the page has several.
#let place-header(config, content) = {
  if config.page.columns > 1 {
    place(top, scope: "parent", float: true, block(width: 100%, content))
  } else { content }
}
