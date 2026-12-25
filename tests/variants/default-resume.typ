// The template's resume with default styling, compiled from the source tree.
#import "/src/lib.typ": setup
#let (resume, experience-entry, education-entry, project-entry, certificates, skills) = setup(
  style: toml("/template/dope-cv.toml"),
  date: datetime(year: 2026, month: 12, day: 25),
  personal: (
    first-name: "John",
    last-name: "Smith",
    positions: ("Software Engineer", "Software Architect", "Developer"),
    address: "111 Example St. Example City, EX 11111",
    picture: image("/template/assets/profile.png"),
    contacts: (email: "js@example.com", phone: "(+1) 111-111-1111", github: "example",
      youtube: (text: "My channel", icon: "youtube", link: "https://example.com")),
  ),
)
#show: resume
= Experience
#experience-entry(title: "Senior Software Engineer", location: "Example City, EX", date: "2019 - Present", description: "Example, Inc.", link: "https://example.com")[
  - #lorem(20)
  - #lorem(15)
]
#experience-entry(title: "Intern", location: "Example City, EX")[#lorem(30)]
= Skills
#skills(("Programming Languages": (strong("C++"), "Rust"), "Spoken Languages": (strong("English"), "Spanish")))
= Certificates
#certificates((name: "Certified Kubernetes Administrator", issuer: "CNCF", date: "2026"))
