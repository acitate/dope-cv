// expect: dope-cv.toml: `colors.accent` is "#12345". Expected a hex color such as "#262F99"
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[colors]\naccent = \"#12345\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
