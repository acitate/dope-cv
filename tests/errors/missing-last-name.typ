// expect: cv.typ: `personal.last-name` is missing.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (first-name: "John"),
)
