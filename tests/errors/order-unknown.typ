// expect: dope-cv.toml: `header.order` contains "nmae". Expected names from: name, positions, address, contacts. Did you mean "name"?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header]\norder = [\"nmae\", \"contacts\"]")),
  personal: (first-name: "John", last-name: "Smith"),
)
