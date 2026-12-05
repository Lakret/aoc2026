:- use_module(library(dcg/basics)).
:- use_module(library(clpfd)).
:- use_module(library(ordsets)).

input(Buttons) :- phrase_from_file(buttons(Buttons), 'inputs/d05.txt').

buttons([]) --> eos, !.
buttons([Button|Rest]) --> button_wrap(Button), (" "; "\n"), !, buttons(Rest).

button_wrap(X) --> "[", button(X), "]".

button(bksp) --> "bksp".
button(oct) --> "oct".
button(btn(X)) --> integer(X).
button('*'(Arg)) --> "*", integer(Arg).
button('/'(Arg)) --> "/", integer(Arg).
button('->'(Arg1, Arg2)) --> integer(Arg1), "->", integer(Arg2).

%% press(+State0, +Button, -State1).
%  Pressing `Button` when `State0` is displayed shows `State1`.
press(0, '*'(_), 0) :- !.
press(S0, '*'(X), S1) :-
  S1 #= S0 * X,
  S1 < 10000.

press(S0, '/'(X), S1) :-
  S0 #> 0,
  S1 #= S0 div X.

press(0, btn(X), X) :- !.
press(S0, btn(X), S1) :-
  number_string(S0, S0Str),
  number_string(X, XStr),
  string_concat(S0Str, XStr, S1Str),
  number_string(S1, S1Str),
  S1 < 10000.

press(S0, '->'(Arg1, Arg2), S1) :-
  number_string(S0, S0Str),
  number_string(Arg1, Arg1Str),
  number_string(Arg2, Arg2Str),
  split_string(S0Str, Arg1Str, "", Chunks),
  atomics_to_string(Chunks, Arg2Str, S1Str),
  number_string(S1, S1Str).

press(S0, oct, S1) :-
  format(string(S), '~8r', [S0]),
  number_string(S1, S),
  S1 < 10000.

press(S0, bksp, S1) :-
  S1 #= S0 div 10.

%% next_states(+InitState, +Buttons, -NextState).
%  Provides choice points for pressing any button in the `Buttons` list
%  to transition from `InitState` to `NextState`.
next_states(S0, Buttons, S1) :-
  member(Button, Buttons),
  press(S0, Button, S1).

%% all_possible_numbers(+InitStates, +Buttons, -Set).
%  `Set` is a set of all possible displayed values when one of the `Buttons`
%  is pressed while we are in one of the `InitStates`.
all_possible_numbers(InitStates, Buttons, Set) :-
  setof(S1, S0^(member(S0, InitStates), next_states(S0, Buttons, S1)), Set).

%% iterate(+N, +Buttons, -AllSolutions).
%  Returns a set of all possible states `AllSolutions`
%  achieved by pressing a button in `Buttons` `N` times.
iterate(N, Buttons, AllSolutions) :-
  iterate(N, [0], Buttons, [], AllSolutions).

iterate(0, _, _, Acc, Acc) :- !.
iterate(N, InitStates, Buttons, Acc, AllSolutions) :-
  N > 0,
  all_possible_numbers(InitStates, Buttons, NextStates),
  ord_union(Acc, NextStates, NewAcc),
  N1 is N - 1,
  iterate(N1, NextStates, Buttons, NewAcc, AllSolutions).

p1(Buttons, Ans) :-
  iterate(3, Buttons, Solutions),
  sum_list(Solutions, Ans).

%% iterate_while(+Buttons, -AllStates).
%  Applies new button presses to generate all possible states
%  until no new states are produced.
iterate_while(Buttons, AllStates) :-
  iterate_while(Buttons, [0], [], AllStates).

iterate_while(Buttons, InitStates, Acc, AllStates) :-
  all_possible_numbers(InitStates, Buttons, NextStates),
  (
    ord_subset(NextStates, Acc) ->
      AllStates = Acc;
      (
        ord_union(Acc, NextStates, NewAcc),
        iterate_while(Buttons, NextStates, NewAcc, AllStates)
      )
  ).

p2(Buttons, Ans) :-
  iterate_while(Buttons, AllStates),
  sum_list(AllStates, Ans).

test_buttons([btn(9), '*'(9), '/'(2), (1->9), oct, bksp]).
