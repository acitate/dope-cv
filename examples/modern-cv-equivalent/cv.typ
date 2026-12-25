// The content of modern-cv 0.11.0's sample files, for visual comparison with
// docs/baselines/. dope-cv.toml here reproduces the samples' non-default
// options; with an empty dope-cv.toml the output matches the
// *-defaults baselines instead.
#import "@preview/dope-cv:0.1.0": setup

#let (
  resume, cover-letter,
  experience-entry, education-entry, project-entry, certificates, skills,
  recipient, letter-opening,
) = setup(
  style: toml("dope-cv.toml"),
  language: "en",
  date: datetime(year: 2026, month: 12, day: 25),
  metadata: (description: "John complete resume", keywords: ("Engineer", "Architect")),
  personal: (
    first-name: "John",
    last-name: "Smith",
    positions: ("Software Engineer", "Software Architect", "Developer"),
    address: "111 Example St. Example City, EX 11111",
    picture: image("assets/profile.png"),
    // modern-cv's fixed order. Its empty `scholar: ""` is left out, because
    // dope-cv skips empty contacts (modern-cv rendered it).
    contacts: (
      birth: "January 1, 1990",
      phone: "(+1) 111-111-1111",
      email: "js@example.com",
      github: "ptsouchlos",
      gitlab: "ptsouchlos",
      bitbucket: "DeveloperPaul123",
      codeberg: "ptsou",
      linkedin: "Example",
      twitter: "typstapp",
      bluesky: "ptsou.bsky.social",
      mastodon: "devpaul",
      orcid: "0000-0000-0000-000X",
      website: "https://example.com",
      youtube: (text: "Youtube Channel", icon: "youtube", link: "https://example.com"),
    ),
    credentials: "PhD",
    signature-image: image("assets/signature.png"),
  ),
)
