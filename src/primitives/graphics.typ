// Icons, rules, and framed images.

#import "@preview/fontawesome:0.6.2": fa-icon

/// A Font Awesome icon; `size: auto` follows the surrounding text.
#let icon(name, color: auto, size: auto) = {
  let args = (:)
  if color != auto { args.fill = color }
  if size != auto { args.size = size }
  box(fa-icon(name, ..args))
}

/// A horizontal rule. `length: auto` fills the available width.
#let rule(thickness, color, length: auto) = line(
  length: if length == auto { 100% } else { length },
  stroke: thickness + color,
)

/// An image cropped to a square, circle, or rounded square.
#let framed-image(img, size, shape, corner-radius, border) = {
  let radius = if shape == "circle" { size / 2 } else if shape == "rounded" { corner-radius } else { 0pt }
  block(
    width: size,
    height: size,
    clip: true,
    radius: radius,
    stroke: border,
    {
      set image(width: 100%, height: 100%, fit: "cover")
      img
    },
  )
}

/// An icon followed by a label, bottom-aligned, as used for contacts.
/// `icon-content` may be none.
#let icon-label(icon-content, body, gap) = box({
  set align(bottom)
  if icon-content != none { icon-content }
  box(inset: (left: if icon-content != none { gap } else { 0pt }), body)
})
