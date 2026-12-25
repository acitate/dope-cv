// Unit checks for content helpers in src/primitives/content.typ.
#import "/src/primitives/content.typ": *
#assert.eq(fill-placeholders("Dear {name},", (name: "Sir")), "Dear Sir,")
#assert.eq(fill-placeholders("{name}様", (name: "田中")), "田中様")
#let c = fill-placeholders("Job for {position}", (position: [*X*]))
#assert.eq(type(c), content)
#assert.eq(join-present(("a", "", none, "b"), ", "), "a, b")
#assert.eq(join-present(("", none), ", "), none)
Primitive tests passed.
