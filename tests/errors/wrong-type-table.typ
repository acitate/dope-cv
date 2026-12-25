// expect: dope-cv.toml: `header.first-name` is "John". Expected a table of settings. Write it as a table: [header.first-name] followed by settings such as size = "11pt". If this is your name or other content, it belongs in cv.typ.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header]\nfirst-name = \"John\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
