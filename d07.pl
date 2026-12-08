% It turned out that clpfd is not sufficient here and we should use clpqr instead
:- use_module(library(clpq)).
:- use_module(library(dcg/basics)).
:- use_module(library(pairs)).

input(Input) :- input(Input, 'inputs/d07.txt').

input(Input, Path) :- phrase_from_file(constraints(Input), Path).

constraints([]) --> eos, !.
constraints([Constraint|Rest]) --> constraint(Constraint), "\n", !, constraints(Rest).

constraint(c(Var, at(X, Y))) --> var_name(Var), " is at ", integer(X), ",", integer(Y).
constraint(c(Var, between(VarX, VarY))) --> var_name(Var), " is between ", var_name(VarX), " and ", var_name(VarY).
constraint(c(Var, shift(VarX, DX, DY))) -->
  var_name(Var),
  " is ",
  integer(DX),
  ",",
  integer(DY),
  " from ",
  var_name(VarX).

var_name(VarAtom) -->
  all_upper(Var),
  { atom_codes(VarAtom, Var) }.

all_upper([H|T]) -->
  [H],
  { code_type(H, upper) },
  all_upper(T).
all_upper([]) --> [].


solve(Constraints, Target, point(X, Y)) :-
  % we need to create a shared data structure to make sure that the logic variables are reused
  init_dict(Constraints, Dict),
  % assert all constraints using variables from the dict
  maplist(post_constraint(Dict), Constraints),
  % unify the dict entry with the answer
  get_dict(Target, Dict, point(X, Y)).

init_dict(Constraints, Dict) :-
  % each variable encountered in our constraints gets a dict entry with point(_X, _Y)
  setof(VarName, C^(member(C, Constraints), vars(C, VarName)), VarNames),
  pairs_keys_values(Pairs, VarNames, Points),
  maplist(uninitialized_point, Points),
  dict_pairs(Dict, points, Pairs).

% extracts all variable names encountered in a give constraint
vars(c(Var, at(_, _)), Var).
vars(c(A, between(B, C)), Var) :- member(Var, [A, B, C]).
vars(c(A, shift(B, _, _)), Var) :- member(Var, [A, B]).

uninitialized_point(point(_, _)).

% assert CLPQ constraints on the given variables
post_constraint(Dict, c(Var, at(X, Y))) :-
  get_dict(Var, Dict, point(VX, VY)),
  {VX = X, VY = Y}.
post_constraint(Dict, c(Var, between(VarX, VarY))) :-
  get_dict(Var, Dict, point(VX, VY)),
  get_dict(VarX, Dict, point(VxX, VxY)),
  get_dict(VarY, Dict, point(VyX, VyY)),
  {VX = (VxX + VyX) / 2, VY = (VxY + VyY) / 2}.
post_constraint(Dict, c(Var, shift(VarX, DX, DY))) :-
  get_dict(Var, Dict, point(VX, VY)),
  get_dict(VarX, Dict, point(VxX, VxY)),
  {VX = VxX + DX, VY = VxY + DY}.

p1(Input, X, Y) :-
  solve(Input, 'SHOVEL', point(X, Y)).

p2(Input, X, Y) :-
  solve(Input, 'X', point(X, Y)).
