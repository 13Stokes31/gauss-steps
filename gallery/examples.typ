// Source for the README gallery images. Render with:
//   typst compile --root . --format png --ppi 150 gallery/examples.typ gallery/g{p}.png
#import "/lib.typ": gauss, inverse, linear-system, row-ops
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

// g4 — inverse by Gauss–Jordan, fractions only in the last step
#inverse(((5, 7), (-2, 3)), lang: "es")
#pagebreak()

// g5 — writing the statement of an exercise
#set page(width: auto)
#linear-system(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)))
#pagebreak()

// g6 — row-ops by hand: as many operations as needed on one arrow
$ mat(1, 1, 1; 1, -1, 1; 2, 1, -1; 1, 2, 3)
  #row-ops($F_2 -> F_2 - F_1$, $F_3 -> F_3 - 2F_1$, $F_4 -> F_4 - F_1$)
  mat(1, 1, 1; 0, -2, 0; 0, -1, -3; 0, 1, 2) $
