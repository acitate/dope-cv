// expect: cv.typ: `personal.contacts.githb` is not a known contact type. Did you mean `github`?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (first-name: "John", last-name: "Smith", contacts: (githb: "john")),
)
