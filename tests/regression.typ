// Rendering regression battery for gauss-steps.
// Run from the repository root: `typst compile --root . tests/regression.typ out.pdf`
// Each page is annotated with the expected result; arithmetic is checked separately.
#import "/lib.typ": gauss, linear-system, row-ops, inverse
#set page(width: 17cm, height: auto, margin: 1cm)
#set text(10pt)

// 1. SCD, integer style: F₂ → F₂ − 2F₁, F₃ → F₃ − 3F₁ · F₃ → F₃ − F₂ · F₃ → F₃/2 → (1, 2, 3)
#gauss(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)), augmented: true)
#pagebreak()

// 2. Same, Spanish: F rows, "sistema compatible determinado (SCD)", "Solución"
#gauss(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)), augmented: true, lang: "es")
#pagebreak()

// 3. Non-unit pivot: F₂ → 2F₂ − 3F₁, F₃ → 2F₃ − 5F₁; last row simplified with sign (−F₃/12)
#gauss(((2, 3, 1, 1), (3, -2, 4, 9), (5, 1, -1, 4)), augmented: true, lang: "es")
#pagebreak()

// 4. SCI: zero row; solution (−1 + λ, 3 − 2λ, λ), λ ∈ ℝ
#gauss(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 7)), augmented: true, lang: "es")
#pagebreak()

// 5. SI: last row 0 0 0 | 1; rg(A) = 2 ≠ rg(A*) = 3; no solution line
#gauss(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 8)), augmented: true, lang: "es")
#pagebreak()

// 6. Swap to bring a ±1 pivot up: F₁ ↔ F₂ first
#gauss(((3, 1, 2, 7), (1, -1, 1, 2), (2, 2, -1, 1)), augmented: true, lang: "es")
#pagebreak()

// 7. Fraction style: F₂ → F₂ − 3/2 F₁ (fractions appear in the matrices)
#gauss(((2, 1, 1), (3, 1, 2)), augmented: true, style: "fraction")
#pagebreak()

// 8. Fractions in the input, integer style: first step clears denominators (F₁ → 6F₁)
#gauss((("1/2", "1/3", 1), (1, 1, 2)), augmented: true, lang: "es")
#pagebreak()

// 9. Plain matrix → rank; initial R₁ → R₁/2
#gauss(((2, 4, 6), (1, 3, 5), (3, 5, 8)))
#pagebreak()

// 10. 4×4 system, per-line: 2 (wraps; each new line starts with its ~)
#gauss(((1, 1, 1, 1, 10), (1, -1, 1, -1, -2), (2, 1, -1, 1, 3), (1, 2, 3, -1, 10)),
  augmented: true, lang: "es", per-line: 2)
#pagebreak()

// 11. Free unknown in the middle (y): (x, y, z) = (… − 2λ, λ, …)
#gauss(((1, 2, 1, 4), (2, 4, 3, 9)), augmented: true, lang: "es")
#pagebreak()

// 12. Options: no simplification; custom variables; custom row name; color; show-system off
#gauss(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)), augmented: true,
  simplify: false, variables: ("a", "b", "c"), row-name: "L", color: rgb("#2b8a3e"), show-system: false)
#pagebreak()

// 13. show-result: false → only the chain
#gauss(((1, 2), (3, 4)), show-result: false)
#pagebreak()

// 14. linear-system: aligned columns, zero coefficients leave gaps, fractions, negative first term
#linear-system(((1, 2, -1, 2), (0, -1, 1, 3), ("1/2", 0, 2, "-3/4"), (-1, 0, 0, 5)))
#pagebreak()

// 15. linear-system without brace, four unknowns named x, y, z, t
#linear-system(((1, 1, 1, 1, 0), (1, -1, 0, 0, 1)), brace: false)
#pagebreak()

// 16. Already echelon: no steps, a single matrix and the discussion
#gauss(((1, 1, 3), (0, 1, 2)), augmented: true, lang: "es")
#pagebreak()

// 17. Proportional rows: the last arrow reads F₃ = F₂ and the row becomes 0 0 0 0
#gauss(((-1, 1, 2, 1), (3, 1, 1, -1), (4, 4, 6, 0)), lang: "es")
#pagebreak()

// 18. Same with proportional: false → F₃ → F₃ − F₂
#gauss(((-1, 1, 2, 1), (3, 1, 1, -1), (4, 4, 6, 0)), lang: "es", proportional: false)
#pagebreak()

// 19. connector: "tilde" — operations above and below a ~
#gauss(((1, 1, 1, 1, 10), (1, -1, 1, -1, -2), (2, 1, -1, 1, 3), (1, 2, 3, -1, 10)),
  augmented: true, lang: "es", connector: "tilde", show-result: false)
#pagebreak()

// 20. final hook: last matrix framed in red with its path "SDSDS" printed under it
#gauss(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 7)), augmented: true, lang: "es", show-result: false,
  final: (m, path) => box(stroke: red, inset: 3pt, stack(spacing: 2pt, m, align(center, text(7pt, path)))))
#pagebreak()

// 21. row-ops by hand: 1, 2, 3 and 5 operations; all the same size; arrow as long as the widest
$ mat(1, 2; 3, 4) #row-ops($F_2 -> F_2 - 3F_1$) mat(1, 2; 0, -2)
  #row-ops($F_2 -> F_2 - 3F_1$, $F_3 -> F_3 - 5F_1$) mat(1; 0; 0)
  #row-ops($F_2 -> F_2 - F_1$, $F_3 -> F_3 - 2F_1$, $F_4 -> F_4 - F_1$) mat(1; 0; 0; 0) $
$ mat(1; 2; 3; 4; 5) #row-ops($F_2 -> F_2 - 2F_1$, $F_3 -> F_3 - 3F_1$, $F_4 -> F_4 - 4F_1$, $F_5 -> F_5 - 5F_1$, color: blue) mat(1; 0; 0; 0; 0) $
#pagebreak()

// 22. row-ops options: above: 3 (all on top), above: 0 (all below), tilde, size: 100%
$ A #row-ops($F_1 <-> F_2$, $F_3 -> F_3 + F_1$, $F_2 = 2F_3$, above: 3) B
  #row-ops($F_1 <-> F_2$, $F_3 -> F_3 + F_1$, above: 0) C
  #row-ops($F_2 -> F_2 - F_1$, $F_3 -> F_3 - F_1$, symbol: "tilde") D
  #row-ops($F_2 -> F_2 - F_1$, size: 100%) E $
#pagebreak()

// 23. inverse (bank example): F₂ → 5F₂ + 2F₁ · F₁ → 29F₁ − 7F₂ · F₁ → 1/145 F₁, F₂ → 1/29 F₂;
//     A⁻¹ = (3/29 −7/29; 2/29 5/29), centered and full size
#inverse(((5, 7), (-2, 3)), lang: "es")
#pagebreak()

// 24. inverse 3×3: the chain wraps by itself (per-line: auto); A⁻¹ with integers
#inverse(((2, 1, 1), (3, 0, 2), (0, -1, 0)), lang: "es")
#pagebreak()

// 25. not invertible: rg(A) = 1 < 2 ⟹ la matriz no tiene inversa
#inverse(((1, 2), (2, 4)), lang: "es", name: "B")
#pagebreak()

// 26. Gauss–Jordan system: F₁ ↔ F₂ first (a 1 to position 1,1); fractions only in the last arrow
#gauss(((3, 1, 2, 7), (1, -1, 1, 2), (2, 2, -1, 1)), augmented: true, lang: "es", method: "gauss-jordan")
#pagebreak()

// 27. pivot: "none" — no swap, starts with F₂ → 3F₂ − F₁
#gauss(((3, 1, 2, 7), (1, -1, 1, 2), (2, 2, -1, 1)), augmented: true, lang: "es", pivot: "none")
#pagebreak()

// 28. Zero system: the equivalent equation is 0 = 0 and both unknowns are free.
#gauss(((0, 0, 0), (0, 0, 0)), augmented: true, lang: "es")
#pagebreak()

// 29. Inconsistent Gauss–Jordan system: the final matrix is (1 0; 0 1).
#gauss(((1, 2), (0, 3)), augmented: true, lang: "es", method: "gauss-jordan")

// 30. The first pair does not fit on this page. Start a new line after the first matrix.
#set page(width: 7cm, height: auto, margin: .5cm)
#set text(11pt)
#gauss(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)), augmented: true, show-result: false)
