// expect: dope-cv.toml: `text.size` is 11. Expected a length with a unit, such as "15mm". Write it as a string with a unit, such as "11pt".
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[text]\nsize = 11")),
  personal: (first-name: "John", last-name: "Smith"),
)
