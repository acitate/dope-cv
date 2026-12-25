// Known contact types: how a plain value becomes a link and a displayed text.
// Icons are styling and live in dope-cv.toml under [header.contact-icon.by-type].
//
// link:    the prefix put before the value, or "as-is" to use the value
//          itself, or none for no link.
// display: "value", "at" (@value), "full-name" (the person's name), or
//          "strip-scheme" (the value without https:// or http://).

#let contact-types = (
  birth: (link: none, display: "value"),
  phone: (link: "tel:", display: "value"),
  email: (link: "mailto:", display: "value"),
  github: (link: "https://github.com/", display: "value"),
  gitlab: (link: "https://gitlab.com/", display: "value"),
  bitbucket: (link: "https://bitbucket.org/", display: "value"),
  codeberg: (link: "https://codeberg.org/", display: "value"),
  forgejo: (link: "as-is", display: "strip-scheme"),
  linkedin: (link: "https://www.linkedin.com/in/", display: "full-name"),
  twitter: (link: "https://twitter.com/", display: "at"),
  telegram: (link: "https://t.me/", display: "at"),
  bluesky: (link: "https://bsky.app/profile/", display: "at"),
  mastodon: (link: "https://mastodon.social/@", display: "at"),
  scholar: (link: "https://scholar.google.com/citations?user=", display: "full-name"),
  orcid: (link: "https://orcid.org/", display: "value"),
  website: (link: "as-is", display: "strip-scheme"),
)

#let at-sign = "@"
#let scheme-pattern = regex("^https?://")

/// Turns the user's contacts dictionary into a list of
/// (type, text, link, icon) items, in the user's order, skipping empty values.
/// full-name is used for display rules that show the person's name.
#let normalize-contacts(contacts, full-name) = {
  let items = ()
  for (type-name, value) in contacts {
    if value == none or value == "" or value == [] { continue }
    if type(value) == dictionary {
      if value.at("text", default: "") in ("", none) { continue }
      items.push((
        type: type-name,
        text: value.text,
        link: value.at("link", default: none),
        icon: value.at("icon", default: none),
      ))
      continue
    }
    let rule = contact-types.at(type-name)
    let shown = if rule.display == "at" {
      at-sign + value
    } else if rule.display == "full-name" {
      full-name
    } else if rule.display == "strip-scheme" and type(value) == str {
      value.replace(scheme-pattern, "")
    } else {
      value
    }
    let target = if rule.link == none or type(value) != str { none } else if rule.link == "as-is" {
      value
    } else {
      rule.link + value
    }
    items.push((type: type-name, text: shown, link: target, icon: none))
  }
  items
}
