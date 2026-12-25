# Settings inventory: modern-cv 0.11.0 → dope-cv

This is the checklist for "everything is customizable". Every hardcoded visual value
and every user-facing string in modern-cv's `src/` is listed below with its new home.

- **Visual values** map to a key in `template/dope-cv.toml`. `D.` stands for a
  per-document override table (`[resume.…]` or `[cover-letter.…]`).
- **Strings** map to a file in `src/content/` or to an argument of `setup` in `cv.typ`.

Source files read: `src/resume.typ`, `src/coverletter.typ`, `src/helpers.typ`,
`src/icons.typ`, `src/colors.typ`, `src/lang.toml`, `src/lib.typ`.

## colors.typ

| Original | Value | dope-cv key |
| --- | --- | --- |
| `darknight` | `#131A28` | `colors.strong` |
| `darkgray` | `#333333` | `colors.text` |
| `gray` | `#5d5d5d` | `colors.muted` |
| `default-accent` | `#262F99` | `colors.accent` |
| `default-location` | `#333333` | (unused in original, see bugs) — `entry.location.color` |
| built-in `line` stroke color (section rule) | black | `colors.rule` |
| built-in `gray` in footers | `luma(170)` | replaced by `colors.muted` via `footer.*.color` (bug fix) |

## Document-wide (both documents)

| Original | Value | dope-cv key |
| --- | --- | --- |
| `font` | `"Source Sans 3"` | `fonts.body`, `text.font-family` |
| `header-font` | `"Roboto"` | `fonts.display`, `header.first-name.font-family`, `header.last-name.font-family` |
| `text.size` | `11pt` | `text.size` |
| `text.fill` | `darkgray` | `text.color` |
| `text.fallback` | `true` | structural, always on |
| `paper-size` | `"a4"` | `page.paper` |
| `margins` | left/right `15mm`, top/bottom `10mm` | `page.margin.left/right/top/bottom` |
| footer reserve added to bottom margin | `10mm` | `page.footer-reserve` |
| `footer-descent` | `35%` | `page.footer-descent` |
| (none) | — | `page.background`, `page.columns`, `page.column-gap` (new) |
| `par.spacing` | `0.75em` | `paragraph.spacing` |
| `par.justify` | `true` | `paragraph.justify` |
| `par.leading` (Typst default) | `0.65em` | `paragraph.leading` |
| hyphenation (Typst default) | `auto` | `paragraph.hyphenate` |
| `use-smallcaps` | `true` | per-part `letter-case = "small-caps"` |
| `show-footer` | resume `true` | `footer.visible` |

## Footer (`default-footer` in resume.typ and coverletter.typ, duplicated)

| Original | Value | dope-cv key |
| --- | --- | --- |
| text fill | built-in `gray` (bug) | `footer.left/center/right.color` = `"muted"` |
| text size | `8pt` | `footer.left/center/right.size` |
| smallcaps on date and name | `use-smallcaps` | `footer.left/center.letter-case` |
| slot contents | date / name · document / page number | `footer.left`, `footer.center`, `footer.right` → `content` key (`date`, `name`, `document`, `name-and-document`, `page-number`, `none`) |
| name–document separator | `" · "` | `footer.name-separator` |
| page number format | `counter(page).display()` → `"1"` | `footer.page-number-format` |
| `justify-align-3` equal thirds | `1fr 1fr 1fr` | structural |

## Header: resume (`resume` in resume.typ)

| Original | Value | dope-cv key |
| --- | --- | --- |
| alignment of name/positions/address/contacts | `center` | `header.alignment` |
| fixed row order | name, positions, address, contacts | `header.order` |
| name pad bottom | `5pt` | `header.name-space-below` |
| space between first and last name | a word space | `header.name-separator` |
| name size | `32pt` | `header.first-name.size`, `header.last-name.size` |
| name style | `"normal"` | `header.first-name.font-style`, `header.last-name.font-style` |
| first name color / weight | accent / `thin` | `header.first-name.color`, `.font-weight` |
| last name weight / color | `bold` / text | `header.last-name.font-weight`, `.color` |
| zh/ja name order | last name first | `src/content/languages.typ` → `name-order` |
| positions color / size / weight | accent / `9pt` / `regular` | `header.positions.color/size/font-weight` |
| positions smallcaps | `use-smallcaps` | `header.positions.letter-case` |
| positions separator | `"  ·  "` (`sym.dot.c`) | `header.positions.separator` |
| address size / weight | `9pt` / `regular` | `header.address.size/font-weight` |
| `show-address-icon` | `false` | `header.address.show-icon` |
| address icon | `location-crosshairs` | `header.address.icon` |
| contacts size / weight / style | `9pt` / `regular` / `normal` | `header.contacts.size/font-weight/font-style` |
| contacts box height | `9pt` | `header.contacts.item-height` |
| `contact-items-separator` | `h(10pt)` | `header.contacts.separator` (`""`) + `header.contacts.separator-spacing` (`5pt` each side) |
| `contact-items-inset` (icon–text gap) | `(left: 4pt)` plus a word space from markup | `header.contact-icon.gap` (`5.8pt`; `5.6pt` for the cover letter's 8pt contacts) |
| contact icon color | `darknight` | `header.contact-icon.color` |
| icons shown | always | `header.contact-icon.visible` |
| icon per contact type (17 icons in icons.typ) | see below | `header.contact-icon.by-type.<type>` |
| picture/text grid columns | `(1fr, auto)` | `header.text-column-width`, `header.picture-column-width` |
| grid gutter | `10pt` | `header.gutter` |
| grid align | `horizon` | `header.vertical-alignment`, `header.picture.vertical-alignment` |
| picture diameter | `4cm` | `header.picture.size` |
| picture shape | circle (`radius: diameter/2`) | `header.picture.shape` (+ `header.picture.corner-radius` for `rounded`) |
| picture stroke | `0pt` | `header.picture.border` |
| picture placement | right of text | `header.layout` |
| (none) | — | `header.space-below` (new) |

## Header: cover letter (`coverletter` in coverletter.typ)

| Original | Value | dope-cv key |
| --- | --- | --- |
| alignment | `right` | `cover-letter.header.alignment` |
| layout | picture left, columns `(1fr, 2fr)` | `cover-letter.header.layout`, `.picture-column-width`, `.text-column-width` |
| row height | `100pt` | `cover-letter.header.height` |
| picture cell alignment | `left + horizon` | `cover-letter.header.picture.alignment`, `.vertical-alignment` |
| picture | `4cm`, radius `2cm` | same as resume (`header.picture.*`) |
| text cell vertical alignment | top | `cover-letter.header.vertical-alignment` |
| zh/ja last-name/first-name weight | both bold | per-part weight; see differences |
| address size / weight / fill | `9pt` / `bold` / `gray` | `cover-letter.header.address.size/font-weight/color` |
| contacts size / weight | `8pt` / `light` | `cover-letter.header.contacts.size/font-weight` |
| contacts box height | auto | `cover-letter.header.contacts.item-height = "auto"` |
| separator | `box(width: 6pt, align(center, sym.bar.v))` | `cover-letter.header.contacts.separator = "|"`, `.separator-spacing` |

## Contact icons (icons.typ)

| Contact | Icon | dope-cv key |
| --- | --- | --- |
| linkedin | `linkedin` | `header.contact-icon.by-type.linkedin` |
| telegram | `telegram` | `…by-type.telegram` |
| github | `github` | `…by-type.github` |
| gitlab | `gitlab` | `…by-type.gitlab` |
| forgejo | `forgejo` | `…by-type.forgejo` (no contact type existed in original; added) |
| bitbucket | `bitbucket` | `…by-type.bitbucket` |
| codeberg | `codeberg` | `…by-type.codeberg` |
| twitter | `twitter` | `…by-type.twitter` |
| bluesky | `bluesky` | `…by-type.bluesky` |
| mastodon | `mastodon` | `…by-type.mastodon` |
| scholar | `google-scholar` | `…by-type.scholar` |
| orcid | `orcid` | `…by-type.orcid` |
| phone | `square-phone` | `…by-type.phone` |
| email | `envelope` | `…by-type.email` |
| birth | `cake` | `…by-type.birth` |
| website | `globe` | `…by-type.website` |
| address | `location-crosshairs` | `header.address.icon` |
| icon fill | `darknight` | `header.contact-icon.color` |

## Contact link rules (helpers.typ `format-contact-items`) → `src/content/contacts.typ`

| Contact | Link prefix | Display rule |
| --- | --- | --- |
| birth | none | value |
| phone | `tel:` | value |
| email | `mailto:` | value |
| github | `https://github.com/` | value |
| gitlab | `https://gitlab.com/` | value |
| bitbucket | `https://bitbucket.org/` | value |
| codeberg | `https://codeberg.org/` | value |
| linkedin | `https://www.linkedin.com/in/` | full name |
| twitter | `https://twitter.com/` | `@` + value |
| telegram | `https://t.me/` | `@` + value |
| bluesky | `https://bsky.app/profile/` | `@` + value |
| mastodon | `https://mastodon.social/@` | `@` + value |
| scholar | `https://scholar.google.com/citations?user=` | full name |
| orcid | `https://orcid.org/` | value |
| website | value as-is | value without `https?://` |
| custom | `link` as-is | `text` |

## Section headings

| Original | Value | dope-cv key |
| --- | --- | --- |
| level-1 heading size / weight | `16pt` / `regular` + `strong` (= bold) | `section-heading.title.size/font-weight` |
| `colored-headers` | accent / darkgray | `section-heading.title.color` |
| alignment | `left` | `section-heading.alignment` |
| `block(above: 1em)` (set inside, has no effect on the heading block) | — | `section-heading.space-above` (matches actual output) |
| sticky | `true` | `section-heading.keep-with-next` |
| rule | `box(width: 1fr, line(length: 100%))`, 1pt black | `section-heading.layout = "rule-after"`, `section-heading.rule.thickness/color/length` |
| title–rule gap | word space | `section-heading.rule.gap` |
| cover letter heading padding | `(above: 2em, below: 1em)` | `cover-letter.section-heading.space-above/space-below` |
| (none) | — | `section-heading.icon.*` (new) |

## Entries (`resume-entry`, `resume-item`, `justified-header`, `secondary-justified-header`)

| Original | Value | dope-cv key |
| --- | --- | --- |
| `spacing-above` | `1em` | `entry.space-above` |
| `spacing-below` | `0.65em` | `entry.space-below` |
| sticky | `true` | `entry.keep-together` (heading kept with body) |
| layout | title/location row, description/date row | `entry.layout = "two-line"`, `entry.rows` |
| justified-header block above/below | `0.7em` | `entry.row-spacing` |
| title (h2) color / size / style / weight | darkgray / `12pt` / normal / bold | `entry.title.*` |
| location (`secondary-right-header`) size / weight | `11pt` / `medium` | `entry.location.size/font-weight` |
| description (h3) size / weight / smallcaps | `10pt` / `regular` / yes | `entry.description.*` |
| date (`tertiary-right-header`) size / weight | `9pt` / `light` | `entry.date.size/font-weight` |
| `resume-item` size / style / weight / fill | `10pt` / normal / `light` / darknight | `entry.body.*` |
| `resume-item` leading | `0.65em` | `entry.body.leading` |
| `resume-item` block above | `0.5em` | `entry.body.space-above` |
| `resume-item` nested block above/below | `0.75em` / `1.25em` | `entry.body.paragraph-spacing` (effective spacing folded into `entry.space-below`) |
| bullet marker | Typst default `•` | `entry.bullet.marker` |
| list indent | Typst default `0pt` / `0.5em` | `entry.bullet.indent`, `entry.bullet.body-indent` |
| `accent-color`, `location-color` args | ignored (bug) | removed; use `*-entry.title.color`, `*-entry.location.color` |
| (none) | — | `entry.separator` for single-line, `entry.date-column-width` (new) |

## Skills

| Original | Value | dope-cv key |
| --- | --- | --- |
| category size / weight / hyphenate | `11pt` / `bold` / `false` | `skills.category.*`, `skills.category.hyphenate` |
| values size / weight | `11pt` / `light` | `skills.item.*` |
| emphasized value | `strong` on light → `semibold` | `skills.highlighted-item.*` |
| values separator | `", "` | `skills.separator.symbol` |
| `resume-skill-item` columns | `(3fr, 8fr)` | `skills.layout = "rows"`, `skills.category-width`, `skills.items-width` |
| `resume-skill-grid` columns | `(auto, auto)` | `skills.layout = "grid"` (uses the same width keys, `auto`) |
| gutter | `10pt` | `skills.gutter` |
| pad top | `2pt` | `skills.space-above` |
| block below | `0.65em` / `1.25em` | `skills.space-below` |
| (none) | — | `skills.layout = "tags"` + `skills.tag.*` (new) |

## Certifications

| Original | Value | dope-cv key |
| --- | --- | --- |
| `resume-certification` = justified header | name 12pt bold / date 11pt medium | `certificates.name.*`, `certificates.date.*` (new full component) |
| `resume-gpa` | `12pt` italic light; "Cumulative GPA:" | not ported (see differences); use the entry body |

## Cover letter body (coverletter.typ)

| Original | Value | dope-cv key |
| --- | --- | --- |
| `par-spacing` | `1.5em` | `letter.body.paragraph-spacing` |
| body weight | `light` | `letter.body.font-weight` |
| `hiring-entity-info` pad | top/bottom `1.5em` | `letter.recipient-space-above`, `letter.recipient-space-below` |
| hiring-entity par leading | `1em` | `letter.recipient-address.leading` |
| target size / weight | `12pt` / `bold` | `letter.recipient-name.*` |
| date size / weight / style | `9pt` / `light` / `italic` | `letter.date.*` |
| company/street/city size / weight / fill | `9pt` / `regular` / gray | `letter.recipient-address.*`, `letter.recipient-organization.*` |
| company smallcaps | `use-smallcaps` | `letter.recipient-organization.letter-case` |
| address pad | top/bottom `0.65em` | `letter.recipient-address.space-above/space-below` |
| date placement | right of recipient name | `letter.recipient-layout = "date-right"` |
| subject size / weight | `12pt` / `bold` | `letter.subject.*` |
| subject underline | stroke `0.5pt`, offset `0.3em`, no evade | `letter.subject.underline` (stroke or `"none"`), `.underline-offset` |
| salutation weight / fill | `light` / gray | `letter.salutation.*` |
| `letter-heading.padding` | top/bottom `1em` | `letter.salutation.space-above/space-below` |
| `signature-padding` | `(top: 1em)` | `letter.closing.space-above` |
| `signature-alignment` | `left` | `letter.closing.alignment`, `letter.signature.alignment` |
| "Sincerely" weight | `light` | `letter.closing.font-weight` |
| name weight in signature | `bold` | `letter.signature.font-weight` |
| credentials weight | `light` | `letter.credentials.font-weight` |
| `credentials-separator` | `" "` | `letter.credentials.separator` |
| closing note weight / style | `light` / `italic` | `letter.attachment-note.*` |
| closing note placement | `align(bottom)` | `letter.attachment-note.vertical-alignment` |
| fixed order of letter parts | recipient, subject, salutation, body, closing, signature, attachment-note | `letter.recipient-order`, `letter.opening-order`, `letter.ending-order` |
| (none) | — | `letter.*.alignment` on each part (new) |

## lib.typ `github-link`

| Original | Value | dope-cv |
| --- | --- | --- |
| box height | `11pt` | not ported: entries take `link:`, and `location` accepts content |
| icon fill | darkgray | — |
| icon gap | `2pt` | — |
| prefix `https://github.com/` | string | `src/content/contacts.typ` |

## Strings

| Original | Value | dope-cv home |
| --- | --- | --- |
| `lang.toml` keys `resume`, `dear`, `cover-letter`, `attached`, `curriculum-vitae`, `sincerely`, `letter-position-pretext` | 11 languages | `src/content/languages.typ` → `labels`; overridable with `setup(labels: (...))` |
| language codes `gr`, `sp` | non-ISO | renamed `el`, `es`; old codes produce an error naming the new code |
| Japanese | name order only | full translations added (`ja`) |
| `date-formats` (helpers.typ) | per language | `src/content/languages.typ` → `date-format` |
| salutation comma after "Sincerely" except `de` | hardcoded | `src/content/languages.typ` → `closing-punctuation` |
| salutation comma after addressee | hardcoded `,` | `src/content/languages.typ` → `salutation-punctuation` |
| ": " in "Attached: Curriculum Vitae" | `sym.colon` | `src/content/languages.typ` → `attachment-format` |
| PDF title | label `resume` / `cover-letter` | `setup(metadata: (title: …))`, default from labels |
| PDF description | label + name | `setup(metadata: (description: …))` |
| PDF author | first + last name | `setup(metadata: (author: …))` |
| PDF keywords | `()` | `setup(metadata: (keywords: …))` |
| footer date | `datetime.today()` | `setup(date: …)` |
| custom footer content | `footer:` arg | `setup(footer: …)` |
| custom signature / closing | `signature:`, `closing:` args | `setup(signature: …)`, `[letter] ending-order` |
| author fields | `author` dict | `setup(personal: (...))` |
| "Cumulative GPA:" (resume-gpa) | English-only string | not ported |

## How spacing defaults were derived

modern-cv's spacing comes from several interacting rules, so the literal values above
are not always the distances you see:

- `em` inside its heading show rules resolves against Typst's built-in level-1 heading
  size (1.4 × 11pt = 15.4pt), not 11pt. The cover letter's `2em`/`1em` heading padding
  is therefore `30.8pt`/`15.4pt`.
- Adjacent block spacings collapse to the larger value, and `pad` adds on top of them.
- `0.75em` paragraph spacing between header rows resolves at the rows' 9pt size (`6.75pt`).

dope-cv makes every gap one explicit setting. In dope-cv, `em` always means the base
text size, including inside section headings. The defaults were measured against
`docs/baselines/` with pixel row profiles until the default output matched:
`header.name-space-below = 13pt`, `header.row-spacing = 6.75pt`,
`section-heading.space-above/below = 19.9pt/9.8pt`, `entry.space-above/below =
12pt/12.8pt`, `entry.row-spacing = 8pt`, `entry.body.space-above = 6.2pt`, and
`skills.row-spacing = 9pt`. The cover letter keeps modern-cv's padding model
(`letter.recipient-space-*`, `letter.salutation.space-*`), so its values are the
originals.

## Bugs in the original, and how dope-cv fixes them

| Bug | Fix |
| --- | --- |
| Header, footer, page setup, and metadata duplicated in two files | `src/documents/page.typ` is shared |
| Literal sizes and weights scattered through functions | All moved to `dope-cv.toml` |
| `accent-color` / `location-color` ignored in `resume-entry` | Removed; styling lives in `[*-entry.title]` / `[*-entry.location]` |
| `profile-picture` defaults to `image` | `personal.picture` is optional; when omitted, the layout falls back to `no-picture` |
| Footer uses built-in `gray` | Footer parts use `colors.muted` |
| Contact items from a fixed `if` chain | Data table in `content/contacts.typ`; order follows the user's dictionary |
| Empty contact value renders | Empty values are skipped |
| `gr`, `sp` codes; Japanese untranslated | `el`, `es`; `ja` added |
| `hiring-entity-info`, `letter-heading` need language re-passed | `recipient` and `letter-opening` are bound by `setup` |
| Entry heading and body are two calls | One call: `project-entry(...)[body]` |
