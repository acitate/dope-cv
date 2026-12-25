// Shared sample content for variant tests. Each variant passes its own
// styling as a TOML string (usually from a ```toml raw block).
#import "/src/lib.typ": setup

#let date = datetime(year: 2026, month: 12, day: 25)

#let personal = (
  first-name: "John",
  last-name: "Smith",
  positions: ("Software Engineer", "Software Architect"),
  address: "111 Example St. Example City, EX 11111",
  picture: image("/template/assets/profile.png"),
  contacts: (
    email: "js@example.com",
    phone: "(+1) 111-111-1111",
    github: "example",
    website: "https://example.com",
    youtube: (text: "My channel", icon: "youtube", link: "https://example.com"),
  ),
  credentials: "PhD",
  signature-image: image("/template/assets/signature.png"),
)

#let style-from(source) = toml(bytes(if type(source) == content { source.text } else { source }))

#let parts(source, ..args) = setup(
  style: style-from(source),
  date: date,
  personal: personal,
  ..args,
)

#let certificate-list = (
  (name: "Certified Kubernetes Administrator", issuer: "Linux Foundation", date: "Jan 2026", credential-id: "cka-12345"),
  (name: "Solutions Architect – Professional", issuer: "Amazon Web Services", date: "Mar 2025", expires: "Mar 2028", link: "https://example.com", description: "Designing distributed systems on AWS."),
  (name: "A certificate with a deliberately very long name that will need to wrap onto a second line", date: "2024"),
  (name: "Name only"),
)

/// A one-page resume exercising every component.
#let sample-resume(source, ..args) = {
  let p = parts(source, ..args)
  show: p.resume
  [= Summary]
  [#lorem(25)

  #lorem(20)]
  [= Experience]
  (p.experience-entry)(
    title: "Senior Software Engineer",
    location: "Example City, EX",
    date: "2019 - Present",
    description: "Example, Inc.",
    link: "https://example.com",
  )[
    - #lorem(18)
    - #lorem(10)
  ]
  (p.experience-entry)(title: "Intern", location: "Example City, EX")[#lorem(20)

    #lorem(12)]
  [= Projects]
  (p.project-entry)(title: "Thread Pool", location: "GitHub", date: "Since May 2024", description: "Designer")[
    - #lorem(14)

    #lorem(40)

    #lorem(8)
  ]
  (p.project-entry)(title: "Title only")[]
  [= Education]
  (p.education-entry)(title: "Example University", location: "Example City, EX", date: "Aug 2014 - May 2019", description: "B.S. in Computer Science")[
    - #lorem(14)

    #lorem(40)

    #lorem(8)
  ]
  [= Skills]
  (p.skills)((
    "Programming Languages": (strong("C++"), strong("Python"), "Rust", "Java"),
    "Spoken Languages": (strong("English"), "Spanish"),
    "Tools": ("Git", (name: "Docker", highlight: true), "Linux"),
  ))
  [= Certificates]
  (p.certificates)(..certificate-list)
  [= Interests]
  lorem(15)
}

/// A cover letter exercising every letter part.
#let sample-letter(source, ..args) = {
  let p = parts(source, ..args)
  show: p.cover-letter
  (p.recipient)(name: "Company Recruitment Team", organization: "Example, Inc.", address: ("1600 Example Parkway", "Example City, EX 94043"))
  (p.letter-opening)(position: "Software Engineer", addressee: "Sir or Madam")
  [= About Me]
  lorem(60)
  [= Why Me?]
  lorem(40)
}
