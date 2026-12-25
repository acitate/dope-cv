// expect: cv.typ: `personal.picture` is the string "assets/profile.png". Write image("assets/profile.png") instead, so Typst finds the file next to cv.typ.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (first-name: "John", last-name: "Smith", picture: "assets/profile.png"),
)
