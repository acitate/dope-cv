// expect: cv.typ: `language` is "xx". Expected one of: de, el, en, es, fr, it, ja, nl, pt, ru, sv, zh.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (first-name: "John", last-name: "Smith"),
  language: "xx",
)
