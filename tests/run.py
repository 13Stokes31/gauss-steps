#!/usr/bin/env python3
"""Check arithmetic, rendering, and expected errors using only Python and Typst."""

from fractions import Fraction
import os
from pathlib import Path
import random
import subprocess


ROOT = Path(__file__).resolve().parent.parent
TYPST = os.environ.get("TYPST", "typst")


def compile_typst(*, path=None, source=None):
    return subprocess.run(
        [TYPST, "compile", "--root", str(ROOT), "--format", "pdf",
         str(path) if path else "-", os.devnull],
        input=source, text=True, capture_output=True, cwd=ROOT,
    )


def require_success(result, name):
    if result.returncode != 0:
        raise AssertionError(f"{name}:\n{result.stderr}")
    print(f"PASS {name}")


def rank(rows):
    """Rank over the rationals with Python's Fraction (independent oracle)."""
    m = [[Fraction(x) for x in row] for row in rows]
    r = 0
    for c in range(len(m[0]) if m else 0):
        p = next((i for i in range(r, len(m)) if m[i][c] != 0), None)
        if p is None:
            continue
        m[r], m[p] = m[p], m[r]
        for i in range(len(m)):
            if i != r and m[i][c] != 0:
                f = m[i][c] / m[r][c]
                m[i] = [a - f * b for a, b in zip(m[i], m[r])]
        r += 1
    return r


def unique_solution(rows):
    n = len(rows[0]) - 1
    m = [[Fraction(x) for x in row] for row in rows]
    for c in range(n):
        p = next(i for i in range(c, len(m)) if m[i][c] != 0)
        m[c], m[p] = m[p], m[c]
        m[c] = [a / m[c][c] for a in m[c]]
        for i in range(len(m)):
            if i != c and m[i][c] != 0:
                f = m[i][c]
                m[i] = [a - f * b for a, b in zip(m[i], m[c])]
    return [m[i][n] for i in range(n)]


def typ_value(x):
    x = Fraction(x)
    return str(x.numerator) if x.denominator == 1 else f'"{x.numerator}/{x.denominator}"'


def typ_rows(rows):
    return "(" + "".join("(" + "".join(typ_value(x) + "," for x in r) + ")," for r in rows) + ")"


def typ_frac(x):
    x = Fraction(x)
    return f"({x.numerator}, {x.denominator})"


def random_case(rng):
    """A random system, biased towards classroom shapes and singular cases."""
    m = rng.randint(1, 4)
    n = rng.randint(1, 4)
    rows = [[rng.randint(-6, 6) for _ in range(n + 1)] for _ in range(m)]
    if m >= 2 and rng.random() < 0.4:
        # make one row a combination of two others (→ SCI or SI)
        i, j = rng.sample(range(m), 2)
        a, b = rng.randint(-2, 2), rng.randint(-2, 2)
        k = rng.randrange(m)
        rows[k] = [a * x + b * y for x, y in zip(rows[i], rows[j])]
        if rng.random() < 0.5:
            rows[k][-1] += rng.choice([-1, 1])
    if rng.random() < 0.15:
        rows = [[Fraction(x, rng.randint(1, 4)) for x in r] for r in rows]
    return rows


def main():
    for path in ("tests/arithmetic.typ", "tests/regression.typ", "gallery/examples.typ"):
        require_success(compile_typst(path=path), path)

    rng = random.Random(20261102)
    lines = ['#import "/tests/check.typ": check']
    counts = {"unique": 0, "infinite": 0, "none": 0}
    for index in range(300):
        rows = random_case(rng)
        style = "fraction" if index % 5 == 4 else "integer"
        method = "gauss-jordan" if index % 2 else "gauss"
        pivot = ("first", "unit", "none")[index % 3]
        coef = [r[:-1] for r in rows]
        r_a, r_aug = rank(coef), rank(rows)
        n = len(rows[0]) - 1
        kind = "none" if r_a < r_aug else ("unique" if r_a == n else "infinite")
        counts[kind] += 1
        call = f'check({typ_rows(rows)}, augmented: true, style: "{style}", method: "{method}", pivot: "{pivot}")'
        lines.append(f"#let res{index} = {call}")
        lines.append(f'#assert(res{index}.at(0) == {r_a} and res{index}.at(1) == {r_aug}, message: "ranks {index}")')
        lines.append(f'#assert(res{index}.at(2) == "{kind}", message: "kind {index}")')
        if kind == "unique":
            expected = "(" + "".join(f"({typ_frac(v)},)," for v in unique_solution(rows)) + ")"
            lines.append(f'#assert(res{index}.at(3) == {expected}, message: "solution {index}")')
        # the same matrix, read as a plain matrix
        lines.append(f'#assert(check({typ_rows(rows)}, style: "{style}", method: "{method}", pivot: "{pivot}").at(0) == {r_aug}, message: "rank {index}")')
    require_success(compile_typst(source="\n".join(lines)),
                    f"300 random systems vs Fraction oracle {counts}")

    # Inverses by Gauss–Jordan on (A | I), against Fraction.
    lines = ['#import "/tests/check.typ": check']
    singular = 0
    for index in range(120):
        n = rng.randint(1, 4)
        a = [[rng.randint(-5, 5) for _ in range(n)] for _ in range(n)]
        if rng.random() < 0.25 and n >= 2:
            a[-1] = [x + y for x, y in zip(a[0], a[1 % n])]
        aug = [row + [1 if i == j else 0 for j in range(n)] for i, row in enumerate(a)]
        r = rank(a)
        style = "fraction" if index % 4 == 3 else "integer"
        pivot = ("first", "unit", "none")[index % 3]
        call = f'check({typ_rows(aug)}, augmented: {n}, method: "gauss-jordan", style: "{style}", pivot: "{pivot}")'
        lines.append(f"#let inv{index} = {call}")
        lines.append(f'#assert(inv{index}.at(0) == {r}, message: "inverse rank {index}")')
        if r == n:
            ref = [[Fraction(x) for x in row] for row in aug]
            # Gauss–Jordan with Fraction (independent of the package)
            for c in range(n):
                p = next(i for i in range(c, n) if ref[i][c] != 0)
                ref[c], ref[p] = ref[p], ref[c]
                ref[c] = [x / ref[c][c] for x in ref[c]]
                for i in range(n):
                    if i != c and ref[i][c] != 0:
                        f = ref[i][c]
                        ref[i] = [x - f * y for x, y in zip(ref[i], ref[c])]
            expected = "(" + "".join("(" + "".join(typ_frac(x) + "," for x in row[n:]) + ")," for row in ref) + ")"
            lines.append(f'#assert(inv{index}.at(4).map(R => R.slice({n})) == {expected}, message: "inverse {index}")')
        else:
            singular += 1
    require_success(compile_typst(source="\n".join(lines)),
                    f"120 random inverses vs Fraction oracle ({singular} singular)")

    negative_cases = [
        ('lib.gauss(((1, 2), (3,)))', "gauss: every row must have the same length"),
        ('lib.gauss((1, 2))', "gauss: `rows` must be an array of rows"),
        ('lib.gauss(((1,),), augmented: true)', "gauss: an augmented matrix needs at least two columns"),
        ('lib.gauss(((1, 2),), style: "magic")', "gauss-steps: `style` must be"),
        ('lib.gauss(((1, 2),), per-line: 0)', "gauss: `per-line` must be auto or a positive integer"),
        ('lib.gauss(((1, "1/0"),))', "gauss-steps: zero denominator"),
        ('lib.gauss(((1, "1/2/3"),))', "gauss-steps: expected an integer or a fraction"),
        ('lib.gauss(((1, 1/99991),))', "gauss-steps: cannot represent"),
        ('lib.gauss(((1, 2, 3),), augmented: true, variables: ("x",))', "gauss: expected 2 variable names"),
        ('lib.linear-system(((1, 2), (1, 2, 3)))', "linear-system: every row must have the same length"),
        ('lib.gauss(((1, 2),), connector: "pipe")', "gauss: `connector` must be"),
        ('lib.gauss(((1, 2),), method: "lu")', "gauss-steps: `method` must be"),
        ('lib.gauss(((1, 2),), pivot: "max")', "gauss-steps: `pivot` must be"),
        ('lib.gauss(((1, 2),), augmented: 2)', "gauss: `augmented` must be true, false, or the number"),
        ('lib.inverse(((1, 2),))', "inverse: the matrix must be square"),
        ('lib.gauss(((1, 2),), final: 3)', "gauss: `final` must be none or a function"),
        ('lib.row-ops($a$, above: 2)', "row-ops: `above` must be auto or an integer"),
        ('lib.row-ops($a$, symbol: "=>")', "row-ops: `symbol` must be"),
        ('lib.row-ops($a$, size: 2pt)', "row-ops: `size` must be a positive ratio"),
        ('lib.row-ops($a$, colour: red)', "row-ops: unknown named argument"),
    ]
    for expression, expected_error in negative_cases:
        result = compile_typst(source=f'#import "/lib.typ" as lib\n#{expression}')
        if result.returncode == 0 or expected_error not in result.stderr:
            raise AssertionError(f"Expected {expected_error!r} for {expression}:\n{result.stderr}")
    print(f"PASS {len(negative_cases)} expected input errors")


if __name__ == "__main__":
    main()
