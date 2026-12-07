% Run with `swipl -g run_tests -t halt d06.plt`.
:- ensure_loaded(d06).
:- begin_tests(d06).

test_input(Input) :- phrase_from_file(edges(Input), 'inputs/d06_test.txt').

test(p1_test) :-
  test_input(Input),
  p1(Input, CentralNode),
  assertion(CentralNode == 6).

test(p1) :-
  input(Input),
  p1(Input, CentralNode),
  assertion(CentralNode == 943).

test(p2_test) :-
  test_input(Input),
  update_db(Input),
  grid(Grid),
  Anchors = [cell(11, 20, 1), cell(10, 22, 2), cell(12, 20, 3)],
  translate_coords(Grid, Anchors, Orientation),
  translate_cell(Grid, Orientation, cell(X, Y, 7)),
  assertion(X == 12),
  assertion(Y == 22).

test(p2) :-
  input(Input),
  p2(Input, X, Y),
  assertion(X == 43),
  assertion(Y == 58).

:- end_tests(d06).
