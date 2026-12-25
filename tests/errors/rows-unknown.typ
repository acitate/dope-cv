// expect: dope-cv.toml: `entry.rows` contains "titel".
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[entry]\nrows = [[\"titel\", \"date\"]]")),
  personal: (first-name: "John", last-name: "Smith"),
)
