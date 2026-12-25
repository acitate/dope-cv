#import "../cv.typ": *

= Experience

#experience-entry(
  title: "Senior Software Engineer",
  location: "Example City, EX",
  date: "2019 - Present",
  description: "Example, Inc.",
  link: "https://example.com",
)[
  - #lorem(20)
  - #lorem(15)
  - #lorem(25)
]

#experience-entry(
  title: "Software Engineer",
  location: "Example City, EX",
  date: "2011 - 2019",
  description: "Previous Company, Inc.",
)[
  // The body doesn't have to be a list.
  #lorem(72)
]

#experience-entry(title: "Intern", location: "Example City, EX")[
  - #lorem(20)
  - #lorem(15)
]
