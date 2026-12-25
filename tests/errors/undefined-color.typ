// expect: dope-cv.toml: `text.color` is "acent". Expected a hex color such as "#262F99" or a name from [colors]: accent, text, muted, strong, rule. Did you mean "accent"?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[text]\ncolor = \"acent\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
