// expect: dope-cv.toml: `header.picture.border` is "thick accent". Expected "none" or a stroke such as "0.5pt", "1pt accent", or "1pt #333333".
#import "/src/lib.typ": setup
#let _ = setup(
  style: toml(bytes("[header.picture]\nborder = \"thick accent\"")),
  personal: (first-name: "John", last-name: "Smith"),
)
