#import "../cv.typ": *

= Certificates

// Only `name` is required. Optional: issuer, date, expires, credential-id,
// link, description, icon.
#certificates(
  (name: "Certified Kubernetes Administrator", issuer: "CNCF", date: "2026"),
  (name: "Solutions Architect", issuer: "AWS", date: "2025", expires: "2028", link: "https://example.com"),
)
