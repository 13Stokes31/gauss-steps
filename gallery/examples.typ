// Source for the README gallery images. Render with:
//   typst compile --root . --format png --ppi 150 gallery/examples.typ gallery/g{p}.png
#import "/lib.typ": gauss, linear-system
#set page(width: 16cm, height: auto, margin: 10pt, fill: white)
#set text(11pt)

// g1 — a 3×3 system, teacher style, with discussion and solution
#gauss(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)), augmented: true)
#pagebreak()

// g2 — Spanish: infinitely many solutions (SCI)
#gauss(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 7)), augmented: true, lang: "es")
#pagebreak()

// g3 — Spanish: inconsistent system (SI), non-unit pivots
#gauss(((2, 3, 1, 1), (4, 1, -3, 2), (6, 4, -2, 5)), augmented: true, lang: "es", color: rgb("#2b8a3e"))
#pagebreak()

// g4 — writing the statement of an exercise
#set page(width: auto)
#linear-system(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)))
