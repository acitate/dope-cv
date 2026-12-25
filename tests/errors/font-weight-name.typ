// expect: dope-cv.toml: `entry.title.font-weight` is "heavy". Expected one of: thin, extralight, light, regular, medium, semibold, bold, extrabold, black, or a number from 100 to 900.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[entry.title]\nfont-weight = \"heavy\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
