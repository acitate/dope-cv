// expect: dope-cv.toml: `labels` looks like wording or document information. It belongs in cv.typ, as an argument of setup(...), not in dope-cv.toml.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[labels]\nresume = \"CV\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
