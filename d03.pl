:- use_module(library(clpfd)).
:- use_module(library(readutil)).

:- dynamic tree/2.

input(Lines) :- input(Lines, 'inputs/d05.txt').

input(Lines, Path) :-
  read_file_to_string(Path, Input0, []),
  string_concat(Input, "\n", Input0),
  split_string(Input, "\n", "", Lines).

recreate_db(Lines) :-
  retractall(tree(_, _)),
  assert_trees(1, Lines).

assert_trees(_, []).
assert_trees(Row, [Line|Rest]) :-
  string_chars(Line, Chars),
  assert_trees_in_row(Row, 1, Chars),
  NextRow is Row + 1,
  assert_trees(NextRow, Rest).

assert_trees_in_row(_Row, _Col, []).
assert_trees_in_row(Row, Col, [Char|Rest]) :-
  (
    Char = '#' ->
      assertz(tree(Row, Col));
      true
  ),
  NextCol is Col + 1,
  assert_trees_in_row(Row, NextCol, Rest).

square(TopRow, LeftColumn, BottomRow, RightColumn) :-
  tree(TopRow, LeftColumn),
  tree(BottomRow, LeftColumn),
  TopRow < BottomRow,
  tree(TopRow, RightColumn),
  LeftColumn < RightColumn,
  BottomRow - TopRow #= RightColumn - LeftColumn,
  tree(BottomRow, RightColumn).

p1(NSquares) :-
  setof(square(TR, LC, BR, RC), square(TR, LC, BR, RC), Squares),
  length(Squares, NSquares).

% ?- input(Lines, 'inputs/d03_test1.txt'), recreate_db(Lines), p1(NSquares).
% ?- input(Lines, 'inputs/d03_test2.txt'), recreate_db(Lines), p1(NSquares).
% ?- input(Lines, 'inputs/d03_test3.txt'), recreate_db(Lines), p1(NSquares).
% ?- input(Lines, 'inputs/d03_test4.txt'), recreate_db(Lines), p1(NSquares).