// The profile picture, sized and shaped by [header.picture].

#import "../primitives/graphics.typ": framed-image

/// style: resolved [header.picture]; img: the image from personal.picture.
#let picture(style, img) = framed-image(img, style.size, style.shape, style.corner-radius, style.border)
