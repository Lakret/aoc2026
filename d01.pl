:- use_module(library(clpfd)).
:- use_module(library(dcg/basics)).
:- use_module(library(pairs)).
:- use_module(library(pio)).

ids([]) --> eos, !.
ids([Int|Ids]) -->
  integer(Int),
  ("\n"; ""),
  !,
  ids(Ids).

input(Ids) :- phrase_from_file(ids(Ids), 'inputs/d01.txt').

%% counted_ids(+Ids, -CountedIds).
%  Takes a list of integer `Ids` and returns a list of pairs `Count-Id`,
%  sorted by `Count` in an ascending order.
%  Uses DCG syntax to pass state between calls to emulate |>.
%  Call with `phrase(counted_ids, Input, Output)`.
counted_ids --> call(msort), call(clumped), call(transpose_pairs).

p1(Ids, Res) :-
  phrase(counted_ids, Ids, CountedIds),
  reverse(CountedIds, Rev),
  [_-Id1, _-Id2, _-Id3 | _] = Rev,
  Id1 * Id2 * Id3 #= Res.

p2(Ids, Res) :-
  phrase(counted_ids, Ids, CountedIds),
  [_-Id1, _-Id2, _-Id3 | _] = CountedIds,
  Id1 * Id2 * Id3 #= Res.

:- begin_tests(d01).

example_input([57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]).

test(p1_example) :-
  example_input(Ids),
  p1(Ids, Ans),
  assertion(Ans == 186276).

test(p1) :-
  input(Ids),
  p1(Ids, Ans),
  assertion(Ans == 392977760).

test(p2_example) :-
  example_input(Ids),
  p2(Ids, Ans),
  assertion(Ans == 193050).

test(p1) :-
  input(Ids),
  p2(Ids, Ans),
  assertion(Ans == 93999312).

:- end_tests(d01).
