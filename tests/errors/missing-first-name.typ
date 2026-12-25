// expect: cv.typ: `personal.first-name` is missing.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (last-name: "Smith"),
)
