// expect: dope-cv.toml: `certificates.order` lists "name" twice. Each name may appear once.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[certificates]\norder = [\"name\", \"name\"]")),
  personal: (first-name: "John", last-name: "Smith"),
)
