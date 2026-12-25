// expect: cv.typ: `language` is "gr". Expected one of: de, el, en, es, fr, it, ja, nl, pt, ru, sv, zh. The code for this language is now "el".
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("")),
  personal: (first-name: "John", last-name: "Smith"),
  language: "gr",
)
