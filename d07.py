"""
To try in IPython:

```
uv tool install --with z3-solver ipython
ipython> from d07 import *
ipython> constraints = read_input()
ipython> p1(constraints)
ipython> p2(constraints)
```

Run with:

```
uv run --with z3-solver --with pytest python -m pytest d07.py
```
"""

from z3 import Real, Solver


def read_input(path="inputs/d07.txt"):
    with open(path) as f:
        return [parse_constraint(line.strip()) for line in f.readlines()]


def parse_constraint(line: str) -> tuple | None:
    match line.split():
        case [var, "is", "at", coords]:
            return ("at", var, _parse_xy(coords))
        case [var1, "is", "between", var2, "and", var3]:
            return ("between", var1, var2, var3)
        case [var1, "is", shift, "from", var2]:
            return ("shift", var1, var2, _parse_xy(shift))


def _parse_xy(xy: str) -> tuple[int, int]:
    [x, y] = [int(v) for v in xy.split(",")]
    return (x, y)


def point(name: str):
    # using Real here is the key to find the correct answer;
    # Z3 finds an answer with Int variables, but it's not correct
    return Real(f"{name}_x"), Real(f"{name}_y")


def build_solver(constraints: list[tuple]) -> Solver:
    solver = Solver()
    for constraint in constraints:
        match constraint:
            case ("at", var, (x, y)):
                vx, vy = point(var)
                solver.add(vx == x)
                solver.add(vy == y)
            case ("shift", var1, var2, (dx, dy)):
                v1x, v1y = point(var1)
                v2x, v2y = point(var2)
                solver.add(v1x == v2x + dx)
                solver.add(v1y == v2y + dy)
            case ("between", var1, var2, var3):
                v1x, v1y = point(var1)
                v2x, v2y = point(var2)
                v3x, v3y = point(var3)
                solver.add(v1x == (v2x + v3x) / 2)
                solver.add(v1y == (v2y + v3y) / 2)
            case _:
                raise RuntimeError(f"unknown constraint {constraint}")
    return solver


def solve(constraints, var) -> tuple[int, int]:
    solver = build_solver(constraints)
    solver.check()
    model = solver.model()
    x, y = point(var)
    return (model[x], model[y])


def p1(constraints) -> tuple[int, int]:
    return solve(constraints, "SHOVEL")


def p2(constraints) -> tuple[int, int]:
    return solve(constraints, "X")


def test_p1():
    constraints = read_input()
    assert p1(constraints) == (11800, 11207)


def test_p2():
    constraints = read_input()
    assert p2(constraints) == (11310, 17924)
