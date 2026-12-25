// Cover letter parts: recipient block, opening (subject and salutation), and
// ending (closing words, signature, attachment note).

#import "../primitives/text.typ": styled
#import "../primitives/content.typ": fill-placeholders, ordered-parts, present
#import "../primitives/layout.typ": horizontal, split-row

#let aligned(part, body) = align(horizontal.at(part.alignment), body)

/// style: resolved [letter]. date: formatted date or none.
#let recipient(style, name: none, organization: none, address: none, date: none) = {
  let lines = if type(address) == array { address.filter(present) } else if present(address) { (address,) } else { () }
  let details = ()
  for part in style.recipient-order {
    if part == "recipient-organization" and present(organization) {
      details.push(styled(style.recipient-organization, organization))
    } else if part == "recipient-address" and lines.len() > 0 {
      details.push(styled(style.recipient-address, lines.join(linebreak())))
    }
  }
  let shown-name = if "recipient-name" in style.recipient-order and present(name) {
    styled(style.recipient-name, name)
  } else { none }
  let shown-date = if present(date) { styled(style.date, date) } else { none }

  // Spacing is padding, so it adds up with the surrounding paragraph spacing.
  set par(spacing: style.opening-paragraph-spacing)
  pad(top: style.recipient-space-above, bottom: style.recipient-space-below, {
    let layout = style.recipient-layout
    if layout == "date-above" and shown-date != none { block(shown-date) }
    if layout == "date-right" {
      if shown-name != none or shown-date != none { split-row(shown-name, shown-date) }
    } else if shown-name != none { block(shown-name) }
    if details.len() > 0 {
      let part = style.recipient-address
      pad(top: part.space-above, bottom: part.space-below, {
        // "em" in the leading means the address's own text size.
        set text(size: part.size)
        set par(leading: part.leading)
        details.join(linebreak())
      })
    }
    if layout == "date-below" and shown-date != none { block(shown-date) }
  })
}

/// labels: (subject, salutation) with {position} and {name} placeholders.
#let letter-opening(style, labels, position: none, addressee: none, subject: auto, salutation: auto) = {
  set par(spacing: style.opening-paragraph-spacing)
  let parts = (:)
  let subject-text = if subject != auto { subject } else if present(position) {
    fill-placeholders(labels.subject, (position: position))
  } else { none }
  if present(subject-text) {
    let part = style.subject
    let body = styled(part, subject-text)
    if part.underline != none {
      body = underline(stroke: part.underline, offset: part.underline-offset, evade: false, body)
    }
    parts.subject = aligned(part, body)
  }
  let salutation-text = if salutation != auto { salutation } else if present(addressee) {
    fill-placeholders(labels.salutation, (name: addressee))
  } else { none }
  if present(salutation-text) {
    let part = style.salutation
    parts.salutation = pad(
      top: part.space-above,
      bottom: part.space-below,
      aligned(part, styled(part, salutation-text)),
    )
  }
  for item in ordered-parts(style.opening-order, parts) { item }
}

/// The lines of the default signature: optional image, then name and credentials.
#let signature-lines(style, person) = {
  let part = style.signature
  let picture = person.at("signature-image", default: none)
  let credentials = person.at("credentials", default: none)
  let lines = ()
  if picture != none {
    lines.push({
      set image(width: part.image-width)
      picture
    })
  }
  let name = styled(part, person.full-name)
  if present(credentials) {
    name += styled(style.credentials, style.credentials.separator + credentials)
  }
  lines.push(name)
  lines
}

/// person: (full-name, credentials, signature-image). labels: (closing,
/// attachment). signature: custom content, or auto.
///
/// When the closing words are directly followed by the signature and both
/// share an alignment, they form one paragraph, so the lines sit at the normal
/// line spacing.
#let letter-ending(style, person, labels, signature: auto) = {
  let lines = (:)
  if present(labels.closing) { lines.closing = (styled(style.closing, labels.closing),) }
  lines.signature = if signature != auto { (signature,) } else { signature-lines(style, person) }
  let note = if present(labels.attachment) {
    let part = style.attachment-note
    let body = aligned(part, styled(part, labels.attachment))
    if part.vertical-alignment == "bottom" { align(bottom, body) } else { body }
  }

  // Group consecutive closing/signature parts that share an alignment.
  let groups = ()
  for name in style.ending-order {
    if name == "attachment-note" {
      if note != none { groups.push((kind: "note")) }
      continue
    }
    if name not in lines { continue }
    let alignment = style.at(name).alignment
    if groups.len() > 0 and groups.last().kind == "lines" and groups.last().alignment == alignment {
      groups.last().lines += lines.at(name)
    } else {
      groups.push((kind: "lines", alignment: alignment, lines: lines.at(name), first: name))
    }
  }
  for group in groups {
    if group.kind == "note" { note } else {
      let top = if group.first == "closing" { style.closing.space-above } else { 0pt }
      pad(top: top, align(horizontal.at(group.alignment), group.lines.join(linebreak())))
    }
  }
}
