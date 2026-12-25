// expect: dope-cv.toml: `header.first-name.color` is "brand". Expected a hex color such as "#262F99" or a name from [colors]: accent, text, muted, strong, rule. To use a new name, add it to [colors] first.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header.first-name]\ncolor = \"brand\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
