// expect: dope-cv.toml: unknown setting `cover-letter.header.layot`. Did you mean `layout`?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[cover-letter.header]\nlayot = \"no-picture\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
