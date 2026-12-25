// Inheritance reach of [text], [entry.title], and [project-entry.title], and
// the layering rules, checked on resolved values.
#import "/src/config/resolve.typ": merge, resolve

#let defaults = toml("/template/dope-cv.toml")
#let r(user, doc: "resume", base: defaults) = resolve(base, user, doc)
#let kinds = ("experience-entry", "education-entry", "project-entry")

#let d = r((:))
#let text-color = rgb("#333333")
#let accent = rgb("#262F99")

// Defaults resolve to Typst values.
#assert.eq(d.header.first-name.size, 32pt)
#assert.eq(d.header.first-name.font-family, ("Roboto",))
#assert.eq(d.header.first-name.color, accent)
#assert.eq(d.text.font-family, ("Source Sans 3",))
#assert.eq(d.page.margin.left, 15mm)
#assert.eq(d.paragraph.spacing, 0.75em)
#assert.eq(d.entry.title.size, 12pt)
#assert.eq(d.project-entry.title.size, 12pt)
#assert.eq(d.project-entry.body.color, rgb("#131A28"))
#assert.eq(d.skills.category-width, 3fr)
#assert.eq(d.page.footer-descent, 35%)
#assert.eq(d.header.picture.border, none)
#assert.eq(d.section-heading.rule.length, auto)

// [text] reaches every part that does not set the key itself…
#let t = r((text: (size: "10pt", color: "#000000", font-family: "Inter")))
#assert.eq(t.skills.item.size, 10pt)
#assert.eq(t.certificates.issuer.size, 10pt)
#assert.eq(t.letter.closing.size, 10pt)
#assert.eq(t.header.last-name.color, rgb("#000000"))
#assert.eq(t.entry.title.font-family, ("Inter",))
#for k in kinds { assert.eq(t.at(k).title.color, rgb("#000000")) }
// …but not parts whose default deliberately differs.
#assert.eq(t.header.first-name.size, 32pt)
#assert.eq(t.header.first-name.color, accent)
#assert.eq(t.header.first-name.font-family, ("Roboto",))
#assert.eq(t.entry.title.size, 12pt)
#assert.eq(t.footer.left.size, 8pt)

// [entry.title] reaches all three entry types and nothing else.
#let e = r((entry: (title: (color: "accent", font-style: "italic"))))
#for k in kinds {
  assert.eq(e.at(k).title.color, accent)
  assert.eq(e.at(k).title.font-style, "italic")
  assert.eq(e.at(k).location.font-style, "normal")
}
#assert.eq(e.certificates.name.color, text-color)
#assert.eq(e.section-heading.title.font-style, "normal")

// [project-entry.title] reaches only project titles.
#let p = r((project-entry: (title: (font-weight: "black"))))
#assert.eq(p.project-entry.title.font-weight, 900)
#assert.eq(p.experience-entry.title.font-weight, 700)
#assert.eq(p.education-entry.title.font-weight, 700)
#assert.eq(p.project-entry.date.font-weight, 300)

// Component-level [entry] settings reach all entry types.
#let l = r((entry: (layout: "single-line")))
#for k in kinds { assert.eq(l.at(k).layout, "single-line") }

// The user's layer wins over the defaults, even over more specific defaults.
#let special = merge(defaults, (project-entry: (title: (color: "muted"))))
#assert.eq(r((:), base: special).project-entry.title.color, rgb("#5d5d5d"))
#assert.eq(r((entry: (title: (color: "accent"))), base: special).project-entry.title.color, accent)
// Within the user's layer, the specific table wins.
#let both = r((entry: (title: (color: "accent")), project-entry: (title: (color: "#00ff00"))))
#assert.eq(both.project-entry.title.color, rgb("#00ff00"))
#assert.eq(both.experience-entry.title.color, accent)

// Per-document tables apply to one document only.
#assert.eq(d.header.alignment, "center")
#assert.eq(r((:), doc: "cover-letter").header.alignment, "right")
#let doc = r((resume: (entry: (title: (size: "20pt")))))
#assert.eq(doc.project-entry.title.size, 20pt)
#assert.eq(r((resume: (entry: (title: (size: "20pt")))), doc: "cover-letter").project-entry.title.size, 12pt)

// Arrays are replaced whole, not merged.
#assert.eq(r((header: (order: ("name",)))).header.order, ("name",))
#assert.eq(r((entry: (rows: (("title", "date"),)))).project-entry.rows, (("title", "date"),))

// Colors and fonts: renaming one value restyles every use.
#let c = r((colors: (accent: "#ff0000"), fonts: (body: ("Inter",))))
#assert.eq(c.header.first-name.color, rgb("#ff0000"))
#assert.eq(c.section-heading.title.color, rgb("#ff0000"))
#assert.eq(c.header.positions.color, rgb("#ff0000"))
#assert.eq(c.skills.item.font-family, ("Inter",))
#assert.eq(c.header.first-name.font-family, ("Roboto",))
// Color names may refer to other names; unknown font names are real families.
#assert.eq(r((colors: (brand: "#00aa00", accent: "brand"))).section-heading.title.color, rgb("#00aa00"))
#assert.eq(r((text: (font-family: ("body", "Noto Sans")))).skills.item.font-family, ("Source Sans 3", "Noto Sans"))

// An empty file gives the defaults.
#assert.eq(r((:)), r(toml(bytes(""))))

Config inheritance tests passed.
