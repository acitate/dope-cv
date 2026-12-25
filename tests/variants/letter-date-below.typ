// Cover letter: date below, no subject underline, centered subject.
#import "_common.typ": *
#sample-letter(```toml
[letter]
recipient-layout = "date-below"
opening-order = ["salutation", "subject"]
[letter.subject]
underline = "none"
alignment = "center"
```)
