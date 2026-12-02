// Invariant checker used by tests/arithmetic.typ and by the cases generated in
// tests/run.py. It re-derives everything the package claims:
//   · replaying every annotated operation on the previous matrix reproduces the
//     matrix drawn after it (so the annotations never lie);
//   · the final matrix is in row-echelon form and its pivots are where reported;
//   · integer style never shows a fraction;
//   · the reported solution actually satisfies the original system.
#import "/lib.typ" as lib

#let _apply(M, op) = {
  if op.kind == "swap" {
    let t = M.at(op.a); M.at(op.a) = M.at(op.b); M.at(op.b) = t
  } else if op.kind == "scale" {
    assert(not lib._fzero(op.k), message: "scale by zero")
    M.at(op.row) = lib._row-scale(op.k, M.at(op.row))
  } else if op.kind == "prop" {
    assert(op.row != op.src, message: "row compared with itself")
    assert(M.at(op.row) == lib._row-scale(op.k, M.at(op.src)),
      message: "annotated as proportional but the rows are not")
    M.at(op.row) = M.at(op.row).map(_ => (0, 1))
  } else {
    assert(op.row != op.src, message: "row combined with itself")
    assert(not lib._fzero(op.a), message: "target row multiplied by zero")
    M.at(op.row) = lib._row-comb(op.a, M.at(op.row), op.b, M.at(op.src))
  }
  M
}

#let _is-echelon(M, ncols, pivots) = {
  let last = -1
  for (r, R) in M.enumerate() {
    let lead = range(ncols).find(j => not lib._fzero(R.at(j)))
    if lead == none {
      // Every later row must also be zero over the columns being reduced.
      for R2 in M.slice(r) { if not R2.slice(0, ncols).all(lib._fzero) { return false } }
      return pivots.len() == r
    }
    if lead <= last { return false }
    if pivots.at(r, default: none) != (r, lead) { return false }
    last = lead
  }
  pivots.len() == M.len()
}

// Returns (rank-A, rank-augmented, kind, values, final matrix) after checking invariants.
// `augmented`: false, true, or the number of right-hand-side columns.
#let check(rows, augmented: false, style: "integer", simplify: true, proportional: true,
  method: "gauss", pivot: "first") = {
  let M0 = rows.map(r => r.map(lib._tofrac))
  let nrhs = if augmented == true { 1 } else if augmented == false { 0 } else { augmented }
  let ncoef = M0.at(0).len() - nrhs
  let E = lib._eliminate(M0, ncoef, style: style, simplify: simplify, proportional: proportional,
    method: method, pivot-rule: pivot)
  let M = M0
  for (n, st) in E.steps.enumerate() {
    assert(st.ops.len() >= 1, message: "empty step")
    for op in st.ops { M = _apply(M, op) }
    assert(M == st.matrix, message: "annotation does not reproduce the drawn matrix")
    // integer style: no fractions, except in the last step of Gauss–Jordan
    if style == "integer" and not (method == "gauss-jordan" and n == E.steps.len() - 1) {
      assert(M.all(R => R.all(lib._fint)), message: "integer style produced a fraction before the last step")
    }
  }
  assert(M == E.matrix, message: "final matrix mismatch")
  let pivot-width = if method == "gauss-jordan" { M0.at(0).len() } else { ncoef }
  assert(_is-echelon(E.matrix, pivot-width, E.pivots), message: "not in echelon form")
  if method == "gauss-jordan" {
    for (r, c) in E.pivots {
      assert(E.matrix.at(r).at(c) == (1, 1), message: "Gauss–Jordan pivot is not 1")
      for i in range(E.matrix.len()) {
        if i != r { assert(lib._fzero(E.matrix.at(i).at(c)), message: "nonzero above/below a pivot") }
      }
    }
  }
  // pivot rule "first": a 1 at (1,1) whenever some row starts with 1
  if pivot == "first" and M0.len() > 0 and E.pivots.len() > 0 and E.pivots.at(0).at(1) == 0 {
    let first-col = M0.map(R => R.at(0))
    let scaled = E.steps.len() > 0 and E.steps.at(0).ops.any(op => op.kind == "scale")
    if not scaled and first-col.contains((1, 1)) {
      let after-swap = if E.steps.len() > 0 and E.steps.at(0).ops.at(0).kind == "swap" {
        E.steps.at(0).matrix } else { M0 }
      assert(after-swap.at(0).at(0) == (1, 1), message: "a row starting with 1 was not brought up")
    }
  }
  let (rA, rAug) = lib._ranks(E, ncoef)
  if nrhs > 1 { return (rA, if method == "gauss-jordan" { rAug } else { none }, none, none, E.matrix) }
  if nrhs == 0 { return (rA, rAug, none, none, E.matrix) }
  let sol = lib._solve(E, ncoef)
  if sol.kind != "none" {
    // Each affine form c₀ + Σ cₖλₖ must satisfy A·x = b identically:
    // A·c₀ = b and A·cₖ = 0 for every parameter.
    let k = sol.params.len()
    for R in M0 {
      for t in range(k + 1) {
        let acc = (0, 1)
        for j in range(ncoef) { acc = lib._fadd(acc, lib._fmul(R.at(j), sol.values.at(j).at(t))) }
        let want = if t == 0 { R.at(ncoef) } else { (0, 1) }
        assert(acc == want, message: "reported solution does not satisfy the system")
      }
    }
    // free unknowns are exactly the parameters
    for (idx, j) in sol.params.enumerate() {
      let f = sol.values.at(j)
      assert(f.enumerate().all(((t, c)) => c == (if t == idx + 1 { (1, 1) } else { (0, 1) })),
        message: "free unknown is not its own parameter")
    }
  }
  (rA, rAug, sol.kind, sol.values, E.matrix)
}
