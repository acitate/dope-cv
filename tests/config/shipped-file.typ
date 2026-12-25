// Editing the shipped template/dope-cv.toml (used as the user's layer) has the
// documented reach: a user who edits it gets the same result as a user who
// writes only the changed setting.
#import "/src/config/resolve.typ": merge, resolve

#let defaults = toml("/template/dope-cv.toml")
#let shipped = toml("/template/dope-cv.toml")
#let kinds = ("experience-entry", "education-entry", "project-entry")
#let edit(change) = resolve(defaults, merge(shipped, change), "resume")

// The shipped file unchanged equals the defaults.
#assert.eq(resolve(defaults, shipped, "resume"), resolve(defaults, (:), "resume"))
#assert.eq(resolve(defaults, shipped, "cover-letter"), resolve(defaults, (:), "cover-letter"))

// [entry.title] edited in the shipped file changes all three entry types.
#let e = edit((entry: (title: (size: "14pt", color: "accent"))))
#for k in kinds {
  assert.eq(e.at(k).title.size, 14pt)
  assert.eq(e.at(k).title.color, rgb("#262F99"))
}

// [project-entry.title] edited in the shipped file changes project titles only.
#let p = edit((project-entry: (title: (font-style: "italic"))))
#assert.eq(p.project-entry.title.font-style, "italic")
#assert.eq(p.experience-entry.title.font-style, "normal")

// [text] edited in the shipped file reaches the parts that inherit it.
#let t = edit((text: (size: "10pt", font-family: "Inter")))
#assert.eq(t.skills.category.size, 10pt)
#assert.eq(t.entry.location.font-family, ("Inter",))
#assert.eq(t.header.first-name.size, 32pt)

// Shipped-file entry parts are all inherited (commented out), so nothing
// blocks an [entry] edit.
#for k in kinds {
  for (part, table) in shipped.at(k) {
    assert(type(table) == dictionary and table.len() == 0, message: k + "." + part + " has an active setting")
  }
}

Shipped-file tests passed.
