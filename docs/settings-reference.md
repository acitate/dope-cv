# Settings reference

Generated from `template/dope-cv.toml` by `scripts/settings-reference.py`; do not edit by hand.

Every text part also accepts the eight [text settings](#text): `font-family`, `font-weight`, `font-style`, `font-stretch`, `size`, `color`, `letter-spacing`, `letter-case`. In the tables below, *inherited* means the line is commented out in the file and the value comes from a more general table.

Any table can also be written under `[resume.…]` or `[cover-letter.…]` to apply to one document only.

## `[colors]`

Add your own names freely. Changing `accent` recolors everything that uses it.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `accent` | `"#262F99"` | names, positions, section titles |
| `text` | `"#333333"` | body text |
| `muted` | `"#5d5d5d"` | secondary text: footer, letter details |
| `strong` | `"#131A28"` | entry bodies and contact icons |
| `rule` | `"#000000"` | section heading rules |

## `[fonts]`

Each role is a family name or a list of fallbacks. Run `typst fonts` to list the fonts Typst can see. Add your own roles freely.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `body` | `["Source Sans 3"]` | running text |
| `display` | `["Roboto"]` | your name in the header |

## `[text]`

Every text part below accepts these same eight keys.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `font-family` | `"body"` | a family name, a list of fallbacks, or a name from [fonts] |
| `font-weight` | `"regular"` | thin \| extralight \| light \| regular \| medium \| semibold \| bold \| extrabold \| black \| 100 to 900 |
| `font-style` | `"normal"` | normal \| italic \| oblique |
| `font-stretch` | `"100%"` | a percentage from "50%" to "200%" |
| `size` | `"11pt"` | a length, such as "11pt" |
| `color` | `"text"` | a hex color such as "#333333", or a name from [colors] |
| `letter-spacing` | `"0pt"` | a length; "0pt" is normal spacing |
| `letter-case` | `"normal"` | normal \| small-caps \| uppercase |

## `[page]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `paper` | `"a4"` | a Typst paper name: "a4", "us-letter", "us-legal", "a5", ... |
| `background` | `"none"` | a color, or "none" for white/transparent |
| `columns` | `1` | number of text columns, 1 or more |
| `column-gap` | `"4%"` | a length or percentage between columns |
| `footer-reserve` | `"10mm"` | extra bottom margin kept free for the footer when it is shown |
| `footer-descent` | `"35%"` | distance from the text area to the footer: a length or a percentage of the reserve |

## `[page.margin]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `top` | `"10mm"` | a length |
| `bottom` | `"10mm"` | a length |
| `left` | `"15mm"` | a length |
| `right` | `"15mm"` | a length |

## `[paragraph]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `spacing` | `"0.75em"` | space between paragraphs |
| `leading` | `"0.65em"` | space between lines of a paragraph |
| `justify` | `true` | true \| false |
| `hyphenate` | `"auto"` | "auto" (follows justify) \| true \| false |
| `first-line-indent` | `"0pt"` | indent of each paragraph's first line |

## `[header]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"picture-right"` | picture-right \| picture-left \| picture-top \| no-picture |
| `alignment` | `"center"` | left \| center \| right   (alignment of the text rows) |
| `vertical-alignment` | `"middle"` | top \| middle \| bottom   (text block next to the picture) |
| `order` | `["name", "positions", "address", "contacts"]` | rows from: name, positions, address, contacts |
| `gutter` | `"10pt"` | space between picture and text |
| `text-column-width` | `"1fr"` | width of the text column: "auto", a length, a percentage, or "1fr"-style fraction |
| `picture-column-width` | `"auto"` | width of the picture column: same values as above |
| `height` | `"auto"` | "auto" or a length: fixed height of the header |
| `name-separator` | `"auto"` | text between first and last name; "auto" uses the language's rule (a space, or none in Chinese and Japanese) |
| `name-space-below` | `"13pt"` | space under the name |
| `row-spacing` | `"6.75pt"` | space between the other header rows |
| `space-below` | `"0pt"` | extra space between the header and the first section |

## `[header.first-name]`

Text settings set here: `font-family = "display"`, `font-weight = "thin"`, `size = "32pt"`, `color = "accent"`.

## `[header.last-name]`

Text settings set here: `font-family = "display"`, `font-weight = "bold"`, `size = "32pt"`.

## `[header.positions]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `separator` | `"  ·  "` | text between positions |

Text settings set here: `size = "9pt"`, `color = "accent"`, `letter-case = "small-caps"`.

## `[header.address]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `show-icon` | `false` | true \| false |
| `icon` | `"location-crosshairs"` | a Font Awesome icon name, see fontawesome.com/search |

Text settings set here: `size = "9pt"`.

## `[header.contacts]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `separator` | `""` | text between contacts, such as "\|" or "·"; "" for space only |
| `separator-spacing` | `"5pt"` | space on each side of the separator |
| `item-height` | `"9pt"` | "auto" or a length: line box height of each contact |

Text settings set here: `size = "9pt"`.

## `[header.contact-icon]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `visible` | `true` | true \| false: show icons before contacts |
| `gap` | `"5.8pt"` | space between icon and text |

Text settings set here: `color = "strong"`, `size = "auto"`.

## `[header.contact-icon.by-type]`

Font Awesome icon for each contact type (fontawesome.com/search). Add a line for any contact type you use in cv.typ.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `birth` | `"cake"` |  |
| `phone` | `"square-phone"` |  |
| `email` | `"envelope"` |  |
| `github` | `"github"` |  |
| `gitlab` | `"gitlab"` |  |
| `bitbucket` | `"bitbucket"` |  |
| `codeberg` | `"codeberg"` |  |
| `forgejo` | `"forgejo"` |  |
| `linkedin` | `"linkedin"` |  |
| `twitter` | `"twitter"` |  |
| `telegram` | `"telegram"` |  |
| `bluesky` | `"bluesky"` |  |
| `mastodon` | `"mastodon"` |  |
| `scholar` | `"google-scholar"` |  |
| `orcid` | `"orcid"` |  |
| `website` | `"globe"` |  |

## `[header.picture]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `shape` | `"circle"` | circle \| rounded \| square |
| `corner-radius` | `"8pt"` | corner radius for shape = "rounded" |
| `border` | `"none"` | "none" or a stroke such as "1pt accent" |
| `alignment` | `"center"` | left \| center \| right   (within its column) |
| `vertical-alignment` | `"middle"` | top \| middle \| bottom |

Text settings set here: `size = "4cm"`.

## `[section-heading]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"rule-after"` | rule-after \| rule-below \| underline \| boxed \| plain \| centered-rules |
| `alignment` | `"left"` | left \| center \| right   (rule-below, underline, boxed, plain) |
| `space-above` | `"19.9pt"` | space above the heading |
| `space-below` | `"9.8pt"` | space below the heading |
| `keep-with-next` | `true` | true \| false: never leave a heading alone at the bottom of a page |
| `box-fill` | `"none"` | boxed layout: background color or "none" |
| `box-inset` | `"4pt"` | boxed layout: padding inside the box |
| `box-radius` | `"2pt"` | boxed layout: corner radius |

## `[section-heading.title]`

Text settings set here: `font-weight = "bold"`, `size = "16pt"`, `color = "accent"`.

## `[section-heading.rule]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `thickness` | `"1pt"` | a length |
| `length` | `"auto"` | "auto" (fill the line) or a length or percentage |
| `gap` | `"auto"` | "auto" (a word space) or a length between title and rule |
| `offset` | `"0pt"` | vertical shift of the rule: positive moves it up |

Text settings set here: `color = "rule"`.

## `[section-heading.icon]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `name` | `"none"` | "none" or a Font Awesome icon shown before every section title |
| `gap` | `"0.4em"` | space between icon and title |

Text settings set here: `color = "accent"`, `size = "auto"`.

## `[entry]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"two-line"` | two-line \| single-line \| date-column |
| `rows` | `[["title", "location"], ["description", "date"]]` | [left, right] pairs from: title, location, date, description, none |
| `separator` | `", "` | single-line layout: text between parts on the same side |
| `date-column-width` | `"20%"` | date-column layout: width of the date column |
| `column-gutter` | `"10pt"` | date-column layout: space after the date column |
| `row-spacing` | `"8pt"` | space between the rows of an entry's heading |
| `space-above` | `"12pt"` | space above each entry |
| `space-below` | `"12.8pt"` | space below each entry |
| `keep-together` | `true` | true \| false: keep an entry's heading on the same page as its body |

## `[entry.title]`

Text settings set here: `font-weight = "bold"`, `size = "12pt"`.

## `[entry.location]`

Text settings set here: `font-weight = "medium"`, `size = "11pt"`.

## `[entry.description]`

Text settings set here: `size = "10pt"`, `letter-case = "small-caps"`.

## `[entry.date]`

Text settings set here: `font-weight = "light"`, `size = "9pt"`.

## `[entry.body]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `leading` | `"0.65em"` | space between lines |
| `space-above` | `"6.2pt"` | space between heading and body |
| `paragraph-spacing` | `"0.75em"` | space between paragraphs and list items |

Text settings set here: `font-weight = "light"`, `size = "10pt"`, `color = "strong"`.

## `[entry.bullet]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `marker` | `"•"` | the bullet symbol, such as "•", "–", "▸" |
| `indent` | `"0pt"` | indent of the bullet |
| `body-indent` | `"0.5em"` | space between bullet and text |

## `[experience-entry]`

Everything here inherits from [entry]. Uncomment a line to change it for this entry type only.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"two-line"` *(inherited)* | two-line \| single-line \| date-column |
| `rows` | `[["title", "location"], ["description", "date"]]` *(inherited)* | [left, right] pairs from: title, location, date, description, none |
| `separator` | `", "` *(inherited)* | single-line layout: text between parts on the same side |
| `date-column-width` | `"20%"` *(inherited)* | date-column layout: width of the date column |
| `column-gutter` | `"10pt"` *(inherited)* | date-column layout: space after the date column |
| `row-spacing` | `"8pt"` *(inherited)* | space between the rows of an entry's heading |
| `space-above` | `"12pt"` *(inherited)* | space above each entry |
| `space-below` | `"12.8pt"` *(inherited)* | space below each entry |
| `keep-together` | `true` *(inherited)* | true \| false: keep an entry's heading on the same page as its body |

## `[experience-entry.title]`

Every setting is inherited from `[entry.title]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[experience-entry.location]`

Every setting is inherited from `[entry.location]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[experience-entry.description]`

Every setting is inherited from `[entry.description]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[experience-entry.date]`

Every setting is inherited from `[entry.date]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[experience-entry.body]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `leading` | `"0.65em"` *(inherited)* | space between lines |
| `space-above` | `"6.2pt"` *(inherited)* | space between heading and body |
| `paragraph-spacing` | `"0.75em"` *(inherited)* | space between paragraphs and list items |

## `[experience-entry.bullet]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `marker` | `"•"` *(inherited)* | the bullet symbol, such as "•", "–", "▸" |
| `indent` | `"0pt"` *(inherited)* | indent of the bullet |
| `body-indent` | `"0.5em"` *(inherited)* | space between bullet and text |

## `[education-entry]`

Everything here inherits from [entry]. Uncomment a line to change it for this entry type only.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"two-line"` *(inherited)* | two-line \| single-line \| date-column |
| `rows` | `[["title", "location"], ["description", "date"]]` *(inherited)* | [left, right] pairs from: title, location, date, description, none |
| `separator` | `", "` *(inherited)* | single-line layout: text between parts on the same side |
| `date-column-width` | `"20%"` *(inherited)* | date-column layout: width of the date column |
| `column-gutter` | `"10pt"` *(inherited)* | date-column layout: space after the date column |
| `row-spacing` | `"8pt"` *(inherited)* | space between the rows of an entry's heading |
| `space-above` | `"12pt"` *(inherited)* | space above each entry |
| `space-below` | `"12.8pt"` *(inherited)* | space below each entry |
| `keep-together` | `true` *(inherited)* | true \| false: keep an entry's heading on the same page as its body |

## `[education-entry.title]`

Every setting is inherited from `[entry.title]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[education-entry.location]`

Every setting is inherited from `[entry.location]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[education-entry.description]`

Every setting is inherited from `[entry.description]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[education-entry.date]`

Every setting is inherited from `[entry.date]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[education-entry.body]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `leading` | `"0.65em"` *(inherited)* | space between lines |
| `space-above` | `"6.2pt"` *(inherited)* | space between heading and body |
| `paragraph-spacing` | `"0.75em"` *(inherited)* | space between paragraphs and list items |

## `[education-entry.bullet]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `marker` | `"•"` *(inherited)* | the bullet symbol, such as "•", "–", "▸" |
| `indent` | `"0pt"` *(inherited)* | indent of the bullet |
| `body-indent` | `"0.5em"` *(inherited)* | space between bullet and text |

## `[project-entry]`

Everything here inherits from [entry]. Uncomment a line to change it for this entry type only.

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"two-line"` *(inherited)* | two-line \| single-line \| date-column |
| `rows` | `[["title", "location"], ["description", "date"]]` *(inherited)* | [left, right] pairs from: title, location, date, description, none |
| `separator` | `", "` *(inherited)* | single-line layout: text between parts on the same side |
| `date-column-width` | `"20%"` *(inherited)* | date-column layout: width of the date column |
| `column-gutter` | `"10pt"` *(inherited)* | date-column layout: space after the date column |
| `row-spacing` | `"8pt"` *(inherited)* | space between the rows of an entry's heading |
| `space-above` | `"12pt"` *(inherited)* | space above each entry |
| `space-below` | `"12.8pt"` *(inherited)* | space below each entry |
| `keep-together` | `true` *(inherited)* | true \| false: keep an entry's heading on the same page as its body |

## `[project-entry.title]`

Every setting is inherited from `[entry.title]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[project-entry.location]`

Every setting is inherited from `[entry.location]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[project-entry.description]`

Every setting is inherited from `[entry.description]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[project-entry.date]`

Every setting is inherited from `[entry.date]` (shown commented out in the file). Uncomment one to change it for this table only.

## `[project-entry.body]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `leading` | `"0.65em"` *(inherited)* | space between lines |
| `space-above` | `"6.2pt"` *(inherited)* | space between heading and body |
| `paragraph-spacing` | `"0.75em"` *(inherited)* | space between paragraphs and list items |

## `[project-entry.bullet]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `marker` | `"•"` *(inherited)* | the bullet symbol, such as "•", "–", "▸" |
| `indent` | `"0pt"` *(inherited)* | indent of the bullet |
| `body-indent` | `"0.5em"` *(inherited)* | space between bullet and text |

## `[certificates]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"list"` | list \| compact \| grid |
| `order` | `["name", "issuer", "date", "credential-id", "description"]` | parts from: name, issuer, date, credential-id, description |
| `separator` | `", "` | text between parts on the same line |
| `date-range-separator` | `" – "` | text between the date and the expiry date |
| `columns` | `2` | grid layout: number of cards per row |
| `gutter` | `"8pt"` | grid layout: space between cards |
| `card-fill` | `"none"` | grid layout: card background color or "none" |
| `card-border` | `"0.5pt muted"` | grid layout: card border stroke or "none" |
| `card-inset` | `"6pt"` | grid layout: padding inside each card |
| `card-radius` | `"3pt"` | grid layout: card corner radius |
| `item-spacing` | `"0.65em"` | space between certificates |
| `space-above` | `"12pt"` | space above the list |
| `space-below` | `"0.7em"` | space below the list |

## `[certificates.name]`

Text settings set here: `font-weight = "bold"`, `size = "12pt"`.

## `[certificates.issuer]`

Text settings set here: `font-style = "italic"`, `color = "muted"`.

## `[certificates.date]`

Text settings set here: `font-weight = "medium"`.

## `[certificates.credential-id]`

Text settings set here: `size = "9pt"`, `color = "muted"`.

## `[certificates.description]`

Text settings set here: `font-weight = "light"`, `size = "10pt"`, `color = "strong"`.

## `[certificates.icon]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `name` | `"none"` | "none" or a Font Awesome icon shown before each name (a certificate's own `icon` wins) |
| `gap` | `"0.4em"` | space between icon and name |

Text settings set here: `color = "accent"`, `size = "auto"`.

## `[skills]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"rows"` | rows \| grid \| tags |
| `category-width` | `"3fr"` | rows/tags: category column width ("auto", length, percentage, fraction) |
| `items-width` | `"8fr"` | rows/tags: items column width |
| `columns` | `3` | grid layout: number of categories per row |
| `gutter` | `"10pt"` | space between category and items |
| `row-spacing` | `"9pt"` | space between categories |
| `space-above` | `"2pt"` | space above the skills block |
| `space-below` | `"1.25em"` | space below the skills block |
| `tag-fill` | `"none"` | tags layout: tag background color or "none" |
| `tag-border` | `"0.5pt muted"` | tags layout: tag border stroke or "none" |
| `tag-inset` | `"3pt"` | tags layout: padding inside each tag |
| `tag-radius` | `"3pt"` | tags layout: tag corner radius |
| `tag-spacing` | `"4pt"` | tags layout: space between tags |

## `[skills.category]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `hyphenate` | `false` | true \| false |

Text settings set here: `font-weight = "bold"`.

## `[skills.item]`

Text settings set here: `font-weight = "light"`.

## `[skills.highlighted-item]`

Text settings set here: `font-weight = "semibold"`.

## `[skills.separator]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `symbol` | `", "` | text between skills |

Text settings set here: `font-weight = "light"`.

## `[footer]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `visible` | `true` | true \| false |
| `name-separator` | `" · "` | text between your name and the document name |
| `page-number-format` | `"1"` | a Typst numbering pattern: "1", "i", "1 / 1" (with total), "- 1 -" |

## `[footer.left]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `content` | `"date"` | date \| name \| document \| name-and-document \| page-number \| none |

Text settings set here: `size = "8pt"`, `color = "muted"`, `letter-case = "small-caps"`.

## `[footer.center]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `content` | `"name-and-document"` | date \| name \| document \| name-and-document \| page-number \| none |

Text settings set here: `size = "8pt"`, `color = "muted"`, `letter-case = "small-caps"`.

## `[footer.right]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `content` | `"page-number"` | date \| name \| document \| name-and-document \| page-number \| none |

Text settings set here: `size = "8pt"`, `color = "muted"`.

## `[letter]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `recipient-layout` | `"date-right"` | date-right \| date-above \| date-below |
| `recipient-order` | `["recipient-name", "recipient-organization", "recipient-address"]` | from: recipient-name, recipient-organization, recipient-address |
| `recipient-space-above` | `"1.5em"` | space above the recipient block |
| `recipient-space-below` | `"1.5em"` | space below the recipient block |
| `opening-order` | `["subject", "salutation"]` | from: subject, salutation |
| `opening-paragraph-spacing` | `"0.75em"` | space between paragraphs in the recipient block and the opening |
| `ending-order` | `["closing", "signature", "attachment-note"]` | from: closing, signature, attachment-note |

## `[letter.recipient-name]`

Text settings set here: `font-weight = "bold"`, `size = "12pt"`.

## `[letter.recipient-organization]`

Text settings set here: `size = "9pt"`, `color = "muted"`, `letter-case = "small-caps"`.

## `[letter.recipient-address]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `leading` | `"1em"` | space between address lines |
| `space-above` | `"0.65em"` | space above organization and address |
| `space-below` | `"0.65em"` | space below organization and address |

Text settings set here: `size = "9pt"`, `color = "muted"`.

## `[letter.date]`

Text settings set here: `font-weight = "light"`, `font-style = "italic"`, `size = "9pt"`.

## `[letter.subject]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `alignment` | `"left"` | left \| center \| right |
| `underline` | `"0.5pt"` | "none" or a stroke such as "0.5pt" or "1pt accent" |
| `underline-offset` | `"0.3em"` | distance of the underline below the text |

Text settings set here: `font-weight = "bold"`, `size = "12pt"`.

## `[letter.salutation]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `alignment` | `"left"` | left \| center \| right |
| `space-above` | `"1em"` | a length |
| `space-below` | `"1em"` | a length |

Text settings set here: `font-weight = "light"`, `color = "muted"`.

## `[letter.body]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `paragraph-spacing` | `"1.5em"` | space between paragraphs of the letter |

Text settings set here: `font-weight = "light"`.

## `[letter.closing]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `alignment` | `"left"` | left \| center \| right |
| `space-above` | `"1em"` | space above the closing words |

Text settings set here: `font-weight = "light"`.

## `[letter.signature]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `alignment` | `"left"` | left \| center \| right |
| `image-width` | `"150pt"` | width of your signature image, if you give one |

Text settings set here: `font-weight = "bold"`.

## `[letter.credentials]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `separator` | `"  "` | text between your name and credentials |

Text settings set here: `font-weight = "light"`.

## `[letter.attachment-note]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `alignment` | `"left"` | left \| center \| right |
| `vertical-alignment` | `"bottom"` | top \| bottom: bottom pins it to the end of the page |

Text settings set here: `font-weight = "light"`, `font-style = "italic"`.

## `[cover-letter.header]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `layout` | `"picture-left"` |  |
| `alignment` | `"right"` |  |
| `vertical-alignment` | `"top"` |  |
| `gutter` | `"0pt"` |  |
| `text-column-width` | `"2fr"` |  |
| `picture-column-width` | `"1fr"` |  |
| `height` | `"100pt"` |  |

## `[cover-letter.header.picture]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `alignment` | `"left"` |  |

## `[cover-letter.header.address]`

Text settings set here: `font-weight = "bold"`, `color = "muted"`.

## `[cover-letter.header.contacts]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `separator` | `"|"` |  |
| `separator-spacing` | `"1.5pt"` |  |
| `item-height` | `"auto"` |  |

Text settings set here: `size = "8pt"`, `font-weight = "light"`.

## `[cover-letter.header.contact-icon]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `gap` | `"5.6pt"` |  |

## `[cover-letter.section-heading]`

| Setting | Default | Allowed values |
| --- | --- | --- |
| `space-above` | `"30.8pt"` |  |
| `space-below` | `"15.4pt"` |  |

