// expect: dope-cv.toml: `text.font-family` is 12. Expected a font family name such as "Roboto", a list such as ["Roboto", "Arial"], or a name from [fonts].
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[text]\nfont-family = 12")),
  personal: (first-name: "John", last-name: "Smith"),
)
