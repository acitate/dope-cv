// expect: dope-cv.toml: `personal` looks like a personal detail. Personal details belong in cv.typ, in setup(personal: (...)), not in dope-cv.toml.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[personal]\nfirst-name = \"John\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
