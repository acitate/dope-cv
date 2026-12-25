// Cover letter: date above, right-aligned closing, reordered ending.
#import "_common.typ": *
#sample-letter(```toml
[letter]
recipient-layout = "date-above"
ending-order = ["attachment-note", "closing", "signature"]
[letter.closing]
alignment = "right"
[letter.signature]
alignment = "right"
[letter.attachment-note]
vertical-alignment = "top"
```)
