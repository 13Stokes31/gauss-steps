// Executable arithmetic checks; compiled by tests/run.py.
#import "/lib.typ" as lib
#import "check.typ": check

#let q = lib._tofrac

// The README example: x + 2y − z = 2, 2x − y + z = 3, 3x + y + 2z = 11 → (1, 2, 3).
#let S = ((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11))
#let (rA, rAug, kind, vals, ..) = check(S, augmented: true)
#assert(rA == 3 and rAug == 3 and kind == "unique")
#assert(vals == ((q(1),), (q(2),), (q(3),)))

// Teacher-style operations for that example, in order.
#let E = lib._eliminate(S.map(r => r.map(q)), 3)
#assert(E.steps.len() == 3)
#assert(E.steps.at(0).ops == (
  (kind: "comb", row: 1, a: (1, 1), src: 0, b: (-2, 1)),
  (kind: "comb", row: 2, a: (1, 1), src: 0, b: (-3, 1)),
))
#assert(E.steps.at(1).ops == ((kind: "comb", row: 2, a: (1, 1), src: 1, b: (-1, 1)),))
#assert(E.steps.at(2).ops == ((kind: "scale", row: 2, k: (1, 2)),))
#assert(E.matrix.at(2) == (0, 0, 1, 3).map(q))

// Integer combination with a non-unit pivot: F₂ → 2F₂ − 3F₁ (pivot 2, entry 3).
#let E2 = lib._eliminate(((2, 3, 1, 1), (3, -2, 4, 9), (5, 1, -1, 4)).map(r => r.map(q)), 3)
#assert(E2.steps.at(0).ops.at(0) == (kind: "comb", row: 1, a: (2, 1), src: 0, b: (-3, 1)))

// A ±1 pivot below is swapped up.
#let E3 = lib._eliminate(((3, 1), (1, 2)).map(r => r.map(q)), 2)
#assert(E3.steps.at(0).ops == ((kind: "swap", a: 0, b: 1),))

// Negative leading entry: simplified with the sign, F₃ → −F₃/12.
#let E4 = lib._eliminate(((2, 3, 1, 1), (3, -2, 4, 9), (5, 1, -1, 4)).map(r => r.map(q)), 3)
#assert(E4.steps.at(-1).ops == ((kind: "scale", row: 2, k: (-1, 12)),))

// Infinitely many solutions: x + y + z = 2, y + 2z = 3 → (−1 + λ, 3 − 2λ, λ).
#let (rA, rAug, kind, vals, ..) = check(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 7)), augmented: true)
#assert(rA == 2 and rAug == 2 and kind == "infinite")
#assert(vals == ((q(-1), q(1)), (q(3), q(-2)), (q(0), q(1))))

// Inconsistent.
#let (rA, rAug, kind, vals, ..) = check(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 8)), augmented: true)
#assert(rA == 2 and rAug == 3 and kind == "none")

// Fractions in the input: integer style clears denominators first (F₁ → 6F₁).
#let E5 = lib._eliminate((("1/2", "1/3", 1), (1, 1, 2)).map(r => r.map(q)), 2)
#assert(E5.steps.at(0).ops.at(0) == (kind: "scale", row: 0, k: (6, 1)))
#let _ = check((("1/2", "1/3", 1), (1, 1, 2)), augmented: true)

// Fraction style: F₂ → F₂ − (3/2)F₁, results may be fractional.
#let E6 = lib._eliminate(((2, 1, 1), (3, 1, 2)).map(r => r.map(q)), 2, style: "fraction")
#assert(E6.steps.at(0).ops == ((kind: "comb", row: 1, a: (1, 1), src: 0, b: (-3, 2)),))
#let _ = check(((2, 1, 1), (3, 1, 2)), augmented: true, style: "fraction")

// Rank of plain matrices, including a zero column and a zero matrix.
#assert(check(((2, 4, 6), (1, 3, 5), (3, 5, 8))).at(0) == 3)
#assert(check(((0, 1, 2), (0, 2, 4), (0, 3, 7))).at(0) == 2)
#assert(check(((0, 0), (0, 0))).at(0) == 0)
#assert(check(((1, 2, 3),)).at(0) == 1)

// More unknowns than equations; free unknown in the middle.
#let (rA, rAug, kind, vals, ..) = check(((1, 2, 1, 4), (2, 4, 3, 9)), augmented: true)
#assert(rA == 2 and kind == "infinite")
#assert(vals.at(1) == (q(0), q(1)))   // y is the parameter

// Proportional rows: F₃ = 2F₂ instead of F₃ → F₃ − 2F₂ (the row becomes zero).
#let E7 = lib._eliminate(((-1, 1, 2, 1), (0, 4, 7, 2), (0, 8, 14, 4)).map(r => r.map(q)), 4, simplify: false)
#assert(E7.steps.at(-1).ops.contains((kind: "prop", row: 2, src: 1, k: (2, 1))))
#assert(E7.matrix.at(2) == (0, 0, 0, 0).map(q))
// …and with the shortcut off, the ordinary combination.
#let E8 = lib._eliminate(((1, 2), (2, 4)).map(r => r.map(q)), 2, proportional: false, simplify: false)
#assert(E8.steps.at(0).ops == ((kind: "comb", row: 1, a: (1, 1), src: 0, b: (-2, 1)),))
#let E9 = lib._eliminate(((1, 2), (2, 4)).map(r => r.map(q)), 2, simplify: false)
#assert(E9.steps.at(0).ops == ((kind: "prop", row: 1, src: 0, k: (2, 1)),))
#let _ = check(((1, 2, 3), (2, 4, 6), (-1, -2, -3)), augmented: true)
#let _ = check(((1, 2, 3), (2, 4, 6)), augmented: true, proportional: false)

// Staircase path (pavemat convention): S = down one row, D = right one column.
#let pave(rows, n) = lib._pave(lib._eliminate(rows.map(r => r.map(q)), n), rows.len())
#assert(pave(((1, 2, -1, 2), (2, -1, 1, 3), (3, 1, 2, 11)), 3) == "SDSDSD")
#assert(pave(((1, 1, 1, 2), (1, 2, 3, 5), (2, 3, 4, 7)), 3) == "SDSDS")
#assert(pave(((1, 2, 1), (2, 4, 1), (1, 2, -1)), 3) == "SDDSDS")
#assert(pave(((0, 0), (0, 0)), 2) == "SS")

// row-ops accepts any number of operations and returns math content.
#let _ = lib.row-ops($F_2 -> F_2 - F_1$, $F_3 -> F_3 - F_1$, $F_4 -> F_4 - F_1$, above: 1)

// Pivot rule "first": a row starting with 1 is brought up to position (1,1)…
#let P1 = lib._eliminate(((3, 1), (2, 1), (1, 5)).map(r => r.map(q)), 2)
#assert(P1.steps.at(0).ops == ((kind: "swap", a: 0, b: 2),))
// …but a −1 is not (only a 1), and later pivots are kept as they are.
#let P2 = lib._eliminate(((3, 1, 1), (-1, 2, 1), (2, 5, 1)).map(r => r.map(q)), 3, simplify: false)
#assert(P2.steps.at(0).ops.at(0).kind == "comb")
#let P3 = lib._eliminate(((1, 1, 1), (0, 3, 1), (0, 1, 2)).map(r => r.map(q)), 3)
#assert(P3.steps.at(0).ops.at(0).kind == "comb")      // 3 stays as the second pivot
#let P4 = lib._eliminate(((1, 1, 1), (0, 3, 1), (0, 1, 2)).map(r => r.map(q)), 3, pivot-rule: "unit")
#assert(P4.steps.at(0).ops == ((kind: "swap", a: 1, b: 2),))   // "unit" swaps the 1 up

// Gauss–Jordan, the bank example (5 7 | 1 0; −2 3 | 0 1): F₂ → 5F₂ + 2F₁,
// F₁ → 29F₁ − 7F₂, then F₁ → 1/145 F₁ and F₂ → 1/29 F₂ (fractions only at the end).
#let G = lib._eliminate(((5, 7, 1, 0), (-2, 3, 0, 1)).map(r => r.map(q)), 2, method: "gauss-jordan")
#assert(G.steps.map(st => st.ops) == (
  ((kind: "comb", row: 1, a: (5, 1), src: 0, b: (2, 1)),),
  ((kind: "comb", row: 0, a: (29, 1), src: 1, b: (-7, 1)),),
  ((kind: "scale", row: 0, k: (1, 145)), (kind: "scale", row: 1, k: (1, 29))),
))
#assert(G.matrix.map(R => R.slice(2)) == (("3/29", "-7/29"), ("2/29", "5/29")).map(r => r.map(q)))
#let _ = check(((5, 7, 1, 0), (-2, 3, 0, 1)), augmented: 2, method: "gauss-jordan")
#let (rA, rAug, kind, vals, ..) = check(((3, 1, 2, 7), (1, -1, 1, 2), (2, 2, -1, 1)), augmented: true, method: "gauss-jordan")
#assert(kind == "unique" and vals == ((q("3/4"),), (q("3/4"),), (q(2),)))

// A contradiction supplies a pivot in the right-hand side of the reduced matrix.
#let (rA, rAug, kind, _, reduced) = check(((1, 2), (0, 3)), augmented: true, method: "gauss-jordan")
#assert(rA == 1 and rAug == 2 and kind == "none")
#assert(reduced == ((1, 0), (0, 1)).map(R => R.map(q)))

// Multiple right-hand sides can supply several pivots without changing rank(A).
#let (rA, rAug, _, _, reduced) = check(((1, 2, 4), (0, 3, 0), (0, 0, 5)), augmented: 2, method: "gauss-jordan")
#assert(rA == 1 and rAug == 3)
#assert(reduced == ((1, 0, 0), (0, 1, 0), (0, 0, 1)).map(R => R.map(q)))

// In a narrow column the first matrix fits, but the first pair does not.
#context {
  let automatic = block(width: 6cm, lib.gauss(S, augmented: true, show-result: false))
  let one-per-line = block(width: 6cm, lib.gauss(S, augmented: true, show-result: false, per-line: 1))
  assert.eq(measure(automatic).height, measure(one-per-line).height)
}
