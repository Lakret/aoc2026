import math
from typing import Iterable
from collections import Counter

def parse_input() -> list[int]:
    with open("inputs/d01.txt", "r") as f:
        lines = f.readlines()
        return list(map(int, lines))

def p1(input: Iterable[int]) -> int:
    return math.prod([id for (id, _count) in Counter(input).most_common(3)])

def p2(input: Iterable[int]) -> int:
    least_common = sorted([(count, id) for (id, count) in Counter(input).items()])[:3]
    return math.prod([id for (_count, id) in least_common])


_TEST_INPUT = [57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]
_INPUT = parse_input()

def test_p1():
    assert p1(_TEST_INPUT) == 186276
    assert p1(_INPUT) == 392977760

def test_p2():
    assert p2(_TEST_INPUT) == 193050
    assert p2(_INPUT) == 93999312
