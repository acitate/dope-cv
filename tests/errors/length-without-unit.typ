// expect: dope-cv.toml: `page.margin.left` is "15". Expected a length with a unit, such as "15mm".
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[page.margin]\nleft = \"15\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
