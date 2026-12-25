// Header: no picture, right-aligned, reordered rows, separator, no icons.
#import "_common.typ": *
#sample-resume(```toml
[header]
layout = "no-picture"
alignment = "right"
order = ["name", "contacts", "positions"]
[header.contacts]
separator = "·"
[header.contact-icon]
visible = false
```)
