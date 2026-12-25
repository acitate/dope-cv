// expect: dope-cv.toml: `header.email` looks like a personal detail. Personal details belong in cv.typ, in setup(personal: (...)), not in dope-cv.toml.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header]\nemail = \"js@example.com\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
