// expect: dope-cv.toml: `header.picture.path` looks like a file path. dope-cv.toml cannot load files; pass image("...") in cv.typ instead.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header.picture]\npath = \"assets/me.png\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
