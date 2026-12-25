// Footer: name left, page of total right, center empty.
#import "_common.typ": *
#sample-resume(```toml
[footer]
page-number-format = "1 / 1"
[footer.left]
content = "name"
[footer.center]
content = "none"
[footer.right]
content = "page-number"
size = "10pt"
```)
