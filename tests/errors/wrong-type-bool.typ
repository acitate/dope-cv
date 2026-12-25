// expect: dope-cv.toml: `footer.visible` is "yes". Expected true or false, without quotes.
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[footer]\nvisible = \"yes\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
