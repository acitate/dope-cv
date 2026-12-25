// The cover letter document.

#import "page.typ": document-header, page-setup, place-header
#import "../primitives/text.typ": apply-case, text-args
#import "../components/letter.typ": letter-ending

/// Like resume, plus the letter's labels and an optional custom signature.
#let cover-letter(config, person, contact-items, info, custom-footer, labels, signature, body) = {
  show: page-setup.with(config, info, custom-footer)
  place-header(config, document-header(config, person, contact-items))
  {
    set par(spacing: config.letter.body.paragraph-spacing)
    set text(..text-args(config.letter.body))
    apply-case(config.letter.body, body)
  }
  letter-ending(config.letter, person, labels, signature: signature)
}
