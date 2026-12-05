% Run with `swipl -g run_tests -t halt d05.plt`.
:- ensure_loaded(d05).
:- begin_tests(d05).

test_buttons([btn(9), '*'(9), '/'(2), (1->9), oct, bksp]).

test(p1_test_buttons, true(Answer == 4268)) :-
  test_buttons(Buttons),
  p1(Buttons, Answer).

test(p1_input, true(Answer == 23444)) :-
  input(Buttons),
  p1(Buttons, Answer).

test(p2_test_buttons, true(Answer == 35332647)) :-
  test_buttons(Buttons),
  p2(Buttons, Answer).

test(p2_input, true(Answer == 40914088)) :-
  input(Buttons),
  p2(Buttons, Answer).

:- end_tests(d05).
