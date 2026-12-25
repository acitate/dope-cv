# modern-cv equivalent

This is the content of modern-cv 0.11.0's sample `resume.typ` and `coverletter.typ`,
rewritten for dope-cv, so the two can be compared with `docs/baselines/`.

- `dope-cv.toml` here reproduces the sample files' non-default options: US Letter,
  `|` separators, address icons, no footer, Times New Roman in the letter, and no
  attachment note. Compare with `docs/baselines/resume-*.png` and `coverletter-*.png`.
- With an **empty** `dope-cv.toml`, the output matches modern-cv's *default* options.
  Compare with `docs/baselines/*-defaults-*.png`.

## Measured result

Compared at 100 ppi with pixel row profiles:

- **Cover letter:** every text row is at the same position as modern-cv's, to the
  pixel, on both pages.
- **Resume:** the header and the Experience, Skills, and Education sections are within
  one pixel (0.7pt) of each other. Text below the Projects section starts about 6px
  higher, for the content reason given below.

## Differences, and why

| Difference | Reason |
| --- | --- |
| The `scholar` contact is absent | modern-cv rendered `scholar: ""` as an item (a bug). dope-cv skips empty contacts. With a non-empty scholar value, the header lines are identical. |
| Project locations have no GitHub icon | modern-cv's `github-link` helper put an icon in an 11pt-high box, making those rows taller. dope-cv has no styling helpers in content; pass `link:` instead. This accounts for the 6px offset. |
| Footer text is darker | modern-cv used Typst's built-in `gray` instead of its own. dope-cv uses `colors.muted` (`#5d5d5d`). Change it in `[footer.*]` if you prefer the lighter gray. |
| The cover letter's header shows the resume's contacts | modern-cv's two samples had different personal details. dope-cv uses one `cv.typ` for both documents. |
| The cover letter's serif font | Times New Roman is not installed on the test machine. Typst falls back to Libertinus Serif in both renders. |
