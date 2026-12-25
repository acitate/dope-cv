// Header: square picture, address icon, custom icon per type.
#import "_common.typ": *
#sample-resume(```toml
[header.picture]
shape = "square"
size = "3cm"
[header.address]
show-icon = true
[header.contact-icon.by-type]
email = "at"
phone = "phone"
```)
