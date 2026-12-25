// The resume document.

#import "page.typ": document-header, page-setup, place-header

/// config: resolved style for the resume. person, contact-items, info: from
/// setup. custom-footer: content or auto.
#let resume(config, person, contact-items, info, custom-footer, body) = {
  show: page-setup.with(config, info, custom-footer)
  place-header(config, document-header(config, person, contact-items))
  body
}
