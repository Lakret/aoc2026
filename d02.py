from collections import Counter

def read_input() -> list[str]:
    with open("inputs/d02.txt") as f:
        return list(f.readlines()[0].strip())

_ORDER = ["r", "o", "y", "g", "b", "v"]
_CYCLE = len(_ORDER)

def step(color1, color2):
    pos1, pos2 = _ORDER.index(color1), _ORDER.index(color2)
    if pos2 > pos1:
        return pos2 - pos1
    else:
        return 6 - pos1 + pos2

def p1(program: list[str]):
    steps, prev_color = 0, "r"
    for color in program:
        steps += step(prev_color, color)
        prev_color = color
    return steps

# maximum step order from one color to another
# ["r", ..(reverse of _ORDER without "r")]
_MAX_ORDER = ["r", *_ORDER[::-1][:-1]]


def p2(program: list[str]):
    counts = Counter(program)
    steps, prev_color = 0, "r"
    for color in _MAX_ORDER:
        if counts[color] > 0:
           steps += _CYCLE * (counts[color] - 1) + step(prev_color, color)
           prev_color = color
    return steps


def test_p1():
    program = read_input()
    assert p1(list("obbvb")) == 16
    assert p1(program) == 3880

def test_p2():
    program = read_input()
    assert p2(list("rybryb")) == 32
    assert p2(program) == 6391
