% Run with `swipl -g run_tests -t halt d03.plt`.
:- ensure_loaded(d03).
:- begin_tests(d03).


% ?- input(Lines, 'inputs/d03_test1.txt'), recreate_db(Lines), p1(NSquares).
% ?- input(Lines, 'inputs/d03_test2.txt'), recreate_db(Lines), p1(NSquares).
% ?- input(Lines, 'inputs/d03_test3.txt'), recreate_db(Lines), p1(NSquares).
% ?- input(Lines, 'inputs/d03_test4.txt'), recreate_db(Lines), p1(NSquares).

p1_for_test_input(Path, Ans) :- input(Lines, Path), recreate_db(Lines), p1(Ans).

test(p1_test) :-
  p1_for_test_input('inputs/d03_test1.txt', Ans1),
  assertion(Ans1 == 1),
  p1_for_test_input('inputs/d03_test2.txt', Ans2),
  assertion(Ans2 == 2),
  p1_for_test_input('inputs/d03_test3.txt', Ans3),
  assertion(Ans3 == 5),
  p1_for_test_input('inputs/d03_test4.txt', Ans4),
  assertion(Ans4 == 30).

test(p1) :-
  input(Lines),
  recreate_db(Lines),
  p1(NSquares),
  assertion(NSquares == 364).

test(p2_test) :-
  input(Lines, 'inputs/d03_test5.txt'),
  recreate_db(Lines),
  p2(Ans),
  assertion(Ans == 196).

test(p2) :-
  input(Lines),
  recreate_db(Lines),
  p2(NSquares),
  assertion(NSquares == 1594).

:- end_tests(d03).
