// expect: dope-cv.toml: `skills.item.font-style` is "slanted". Expected one of: normal, italic, oblique.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[skills.item]\nfont-style = \"slanted\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
