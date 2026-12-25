// cv.typ: who you are. This is the only file that wires dope-cv up.
//
// Edit the details below, then compile resume.typ or cover-letter.typ.
// Styling lives in dope-cv.toml; your experience lives in sections/.

#import "@preview/dope-cv:0.1.0": setup

#let (
  resume, cover-letter,
  experience-entry, education-entry, project-entry, certificates, skills,
  recipient, letter-opening,
) = setup(
  style: toml("dope-cv.toml"),
  // en, de, el, es, fr, it, ja, nl, pt, ru, sv, zh
  language: "en",
  personal: (
    first-name: "John",
    last-name: "Smith",
    positions: ("Software Engineer", "Software Architect", "Developer"),
    address: "111 Example St. Example City, EX 11111",
    // Remove this line if you don't want a picture.
    picture: image("assets/profile.png"),
    // Shown in this order. Known names take a plain value: birth, phone,
    // email, github, gitlab, bitbucket, codeberg, forgejo, linkedin, twitter,
    // telegram, bluesky, mastodon, scholar, orcid, website.
    // Anything else takes (text: ..., icon: ..., link: ...).
    contacts: (
      email: "js@example.com",
      phone: "(+1) 111-111-1111",
      website: "https://example.com",
      github: "example",
      linkedin: "example",
      youtube: (text: "My channel", icon: "youtube", link: "https://example.com"),
    ),
    // Used by the cover letter's signature. Both are optional.
    credentials: "PhD",
    signature-image: image("assets/signature.png"),
  ),
)
