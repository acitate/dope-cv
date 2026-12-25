// expect: dope-cv.toml: `header.layout` is "picture-rigth". Expected one of: picture-right, picture-left, picture-top, no-picture.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header]\nlayout = \"picture-rigth\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
