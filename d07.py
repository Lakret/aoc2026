"""
To try in IPython:

```
uv tool install --with z3-solver ipython
ipython> from d07 import *
ipython> p1()
ipython> p2()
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


def vars(constraint) -> list[str]:
    match constraint:
        case ("at", var, _):
            return [var]
        case ("between", var1, var2, var3):
            return [var1, var2, var3]
        case ("shift", var1, var2, _):
            return [var1, var2]
        case _:
            raise RuntimeError(f"unknown constraint {constraint}")


def build_solver(constraints: list[tuple]) -> Solver:
    d = {subvar(var, coord): Real(subvar(var, coord)) for c in constraints for var in vars(c) for coord in ["x", "y"]}

    solver = Solver()
    for constraint in constraints:
        match constraint:
            case ("at", var, (x, y)):
                vx, vy = d[subvar(var, "x")], d[subvar(var, "y")]
                solver.add(vx == x)
                solver.add(vy == y)
            case ("shift", var1, var2, (dx, dy)):
                v1x, v1y = d[subvar(var1, "x")], d[subvar(var1, "y")]
                v2x, v2y = d[subvar(var2, "x")], d[subvar(var2, "y")]
                solver.add(v1x == v2x + dx)
                solver.add(v1y == v2y + dy)
            case ("between", var1, var2, var3):
                v1x, v1y = d[subvar(var1, "x")], d[subvar(var1, "y")]
                v2x, v2y = d[subvar(var2, "x")], d[subvar(var2, "y")]
                v3x, v3y = d[subvar(var3, "x")], d[subvar(var3, "y")]
                solver.add(v1x == (v2x + v3x) / 2)
                solver.add(v1y == (v2y + v3y) / 2)
    return solver


def subvar(var: str, coord: str):
    return f"{var}_{coord}"


def solve(constraints, var) -> tuple[int, int]:
    solver = build_solver(constraints)
    solver.check()
    model = solver.model()
    x, y = model[Real(subvar(var, "x"))], model[Real(subvar(var, "y"))]
    return (x, y)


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
