# TESTING — gauss-steps

## Automated checks

From the repository root, run:

```sh
python3 tests/run.py
```

Only Python 3 (standard library) and Typst are required. The runner checks:

- `tests/arithmetic.typ`: the exact operations chosen for known examples (unit
  pivot, non-unit pivot, swap to a `±1` pivot, sign-aware simplification,
  clearing denominators, fraction style), and the solution of unique,
  infinite and inconsistent systems.
- 300 reproducible random systems (1–4 equations, 1–4 unknowns, many of them
  singular, some with fractions; every fifth one in fraction style; half with
  Gauss–Jordan; the three pivot rules in turn) against an
  independent oracle written with Python's `Fraction`: rank of `A`, rank of `A*`,
  kind of system, and the exact solution when it is unique. Each matrix is also
  checked as a plain matrix (rank only).
- For every one of those cases, `tests/check.typ` verifies the invariants:
  replaying each annotated operation on the previous matrix reproduces the
  matrix drawn after it (a row annotated `Fᵢ = k·Fⱼ` must really be k times
  row j); the final matrix is in row-echelon form with the
  reported pivots; integer style never shows a fraction; the reported solution
  (including every parameter direction of a parametric solution) satisfies the
  original system.
- 120 reproducible random inverses (orders 1–4, a quarter of them singular),
  Gauss–Jordan on `(A | I)`, against Gauss–Jordan written with `Fraction`.
- Gauss–Jordan invariants: every pivot is 1 with zeros above and below it, and
  in integer style no fraction appears before the last step. Pivot rule
  `"first"`: whenever some row starts with 1, the matrix has a 1 at (1,1) after
  the first step.
- `tests/arithmetic.typ` also checks the pivot rules, the exact steps of the
  bank inverse `(5 7; −2 3)`, the proportional-row shortcut (`F₃ = 2F₂`),
  the staircase paths passed to `final`, and `row-ops` with three operations.
- Compilation of all 27 pages of `tests/regression.typ` and the gallery examples.
- 20 expected failures, each checked by its error message.

The complete suite has been verified with Typst 0.14 and 0.15.

To test a different compiler, set `TYPST` to its executable path:

```sh
TYPST=/path/to/typst python3 tests/run.py
```

Compilation and arithmetic checks do not replace visual inspection of layout.

## Visual checks

Render the battery with:

```sh
typst compile --root . tests/regression.typ tests/regression.pdf
```

Then check, page by page:

- [ ] **SCD, integer style** — `R₂ → R₂ − 2R₁` above and `R₃ → R₃ − 3R₁` below the
  first arrow; `R₃ → R₃ − R₂`; `R₃ → 1/2 R₃`; solution `(1, 2, 3)`.
- [ ] **Spanish** — rows named `F`; `rg(A) = rg(A*) = 3 = n.º de incógnitas ⟹
  sistema compatible determinado (SCD)`; *Sistema equivalente*; *Solución*.
- [ ] **Non-unit pivot** — `F₂ → 2F₂ − 3F₁`, `F₃ → 2F₃ − 5F₁`; last step `F₃ → −1/12 F₃`.
- [ ] **SCI** — a zero row; `(−1 + λ, 3 − 2λ, λ), λ ∈ ℝ`.
- [ ] **SI** — last row `0 0 0 | 1`; `rg(A) = 2 ≠ rg(A*) = 3`; no solution line.
- [ ] **Swap** — first step `F₁ ↔ F₂`.
- [ ] **Fraction style** — `R₂ → R₂ − 3/2 R₁`; fractions inside the matrix.
- [ ] **Fractions in the input** — first step `F₁ → 6F₁`.
- [ ] **Plain matrix** — `R₁ → 1/2 R₁` first; ends with `rank(A) = 3`.
- [ ] **4×4, `per-line: 2`** — the chain wraps; every new line starts with its `~`.
- [ ] **Free unknown in the middle** — `y` is the parameter.
- [ ] **Options** — no simplification, variables `a, b, c`, rows `L`, green
  accent, no equivalent system.
- [ ] **`show-result: false`** — only the chain.
- [ ] **`linear-system`** — columns aligned, gaps for zero coefficients,
  fractions, negative first term, `−x = 5`.
- [ ] **`linear-system`, no brace, four unknowns** — `x, y, z, t`.
- [ ] **Already echelon** — a single matrix, then the discussion.
- [ ] **Proportional rows** — the last arrow reads `F₃ = F₂`; the row becomes `0 0 0 0`.
- [ ] **`proportional: false`** — the same step reads `F₃ → F₃ − F₂`.
- [ ] **`connector: "tilde"`** — operations above and below each `~`, never on it.
- [ ] **`final`** — the last matrix framed in red, `SDSDS` printed under it.
- [ ] **`row-ops` by hand** — 1, 2, 3 and 5 operations; all lines the same size;
  each arrow as long as its widest operation; the 5-operation one in blue.
- [ ] **`row-ops` options** — `above: 3` (all on top), `above: 0` (all below),
  `~`, and `size: 100%` (larger than the others).
- [ ] **`inverse`, bank example** — `F₂ → 5F₂ + 2F₁`, `F₁ → 29F₁ − 7F₂`, then
  `F₁ → 1/145 F₁` above and `F₂ → 1/29 F₂` below; `A⁻¹ = (3/29 −7/29; 2/29 5/29)`
  centered, full size.
- [ ] **`inverse` 3×3** — the chain wraps by itself within the page; `A⁻¹` integer.
- [ ] **Not invertible** — `rg(B) = 1 < 2 ⟹ la matriz no tiene inversa`.
- [ ] **Gauss–Jordan system** — `F₁ ↔ F₂` first (a 1 to position 1,1); fractions
  only in the last arrow; solution `(3/4, 3/4, 2)`.
- [ ] **`pivot: "none"`** — no swap; starts with `F₂ → 3F₂ − F₁`.

## Gallery

- [ ] `gallery/g1.png … g6.png` match the current output after any code change:
  `typst compile --root . --format png --ppi 150 gallery/examples.typ gallery/g{p}.png`

## Publishing to Typst Universe

1. Run `python3 tests/run.py` with Typst 0.14 and with the current release, and
   go through the visual checklist above.
2. In `README.md`, change the image and `TESTING.md` links from `.../main/...`
   to the release tag (`.../v0.1.0/...`), commit, then tag and push:
   `git tag v0.1.0 && git push origin main v0.1.0`.
3. Fork [`typst/packages`](https://github.com/typst/packages) and copy the
   repository contents (without `.git`) to `packages/preview/gauss-steps/0.1.0/`.
   The `exclude` list in `typst.toml` keeps `tests/`, `gallery/` and this file
   out of the downloaded bundle.
4. Open a pull request titled `gauss-steps:0.1.0`.
