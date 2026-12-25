// expect: cv.typ: unknown label `labels.closng`. Did you mean `closing`?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (first-name: "John", last-name: "Smith"),
  labels: (closng: "Best,"),
)
