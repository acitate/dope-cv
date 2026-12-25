// expect: dope-cv.toml: unknown setting `project-entry.title.colour`. Did you mean `color`?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[project-entry.title]\ncolour = \"red\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
