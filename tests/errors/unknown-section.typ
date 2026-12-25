// expect: dope-cv.toml: unknown setting `heder`. Did you mean `header`?
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[heder]\nlayout = \"no-picture\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
