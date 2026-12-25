// expect: dope-cv.toml: `text.font-weight` is 950. Expected one of: thin, extralight, light, regular, medium, semibold, bold, extrabold, black, or a number from 100 to 900.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[text]\nfont-weight = 950")),
  personal: (first-name: "John", last-name: "Smith"),
)
