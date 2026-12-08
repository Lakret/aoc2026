:- use_module(library(clpfd)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).

:- dynamic tree/2.

input(Lines) :- input(Lines, 'inputs/d03.txt').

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
  TopRow #< BottomRow,
  tree(TopRow, RightColumn),
  LeftColumn #< RightColumn,
  BottomRow - TopRow #= RightColumn - LeftColumn,
  tree(BottomRow, RightColumn).

p1(NSquares) :-
  setof(square(TR, LC, BR, RC), square(TR, LC, BR, RC), Squares),
  length(Squares, NSquares).

%% square_corners(?TopLeftBottomRightList, ?CornerPointsList).
%  Converts a square defined as top/bottom rows and left/right columns
%  into a square defined as list of 4 corner points, where each point
%  is a point(row, col) struct.
square_corners(
  [TopRow, LeftColumn, BottomRow, RightColumn],
  [TopLeft, BottomLeft, TopRight, BottomRight]
) :-
  TopLeft = point(TopRow, LeftColumn),
  BottomLeft = point(BottomRow, LeftColumn),
  TopRight = point(TopRow, RightColumn),
  BottomRight = point(BottomRow, RightColumn).

rotated_square(point(ARow, ACol), point(BRow, BCol), point(CRow, CCol), point(DRow, DCol)) :-
  % for every combination of 2 trees where A is to the left of B and B is either below or level with A,
  % try to find the remaining 2 trees
  tree(ARow, ACol),
  tree(BRow, BCol),
  % starting at the topmost corner (leftmost on a tie) and go clockwise
  ARow #>= BRow,
  ACol #< BCol,
  DeltaRow #= BRow - ARow,
  DeltaCol #= BCol - ACol,
  % a 90 degree clockwise turn maps (DeltaRow, DeltaCol) to (DeltaCol, -DeltaRow)
  % since square's sides supposed to be the same, we can now check if D tree (below A before the turn)
  % is where we expect it to be
  DRow #= ARow + DeltaCol,
  DCol #= ACol - DeltaRow,
  tree(DRow, DCol),
  % and the same trick works by adding that turned vector to B to find C:
  CRow #= BRow + DeltaCol,
  CCol #= BCol - DeltaRow,
  tree(CRow, CCol).

p2(NSquares) :-
  setof(square(A, B, C, D), rotated_square(A, B, C, D), Squares),
  length(Squares, NSquares).

% ?- input(Lines, 'inputs/d03.txt'), recreate_db(Lines), p2(NSquares).
