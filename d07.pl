:- use_module(library(clpfd)).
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

init_dict(Constraints, Dict) :-
  setof(VarName, C^(member(C, Constraints), vars(C, VarName)), VarNames),
  pairs_keys_values(Pairs, VarNames, Points),
  maplist(uninitialized_point, Points),
  dict_pairs(Dict, points, Pairs).

vars(c(Var, at(_, _)), Var).
vars(c(A, between(B, C)), Var) :- member(Var, [A, B, C]).
vars(c(A, shift(B, _, _)), Var) :- member(Var, [A, B]).

uninitialized_point(point(X, Y)).

solve(Constraints, Target, point(X, Y)) :-
  init_dict(Constraints, Dict),
  maplist(post_constraint(Dict), Constraints),
  get_dict(Target, Dict, point(X, Y)),
  labeling([], [X, Y]).

post_constraint(Dict, c(Var, at(X, Y))) :-
  get_dict(Var, Dict, point(VX, VY)),
  VX #= X,
  VY #= Y.
post_constraint(Dict, c(Var, between(VarX, VarY))) :-
  get_dict(Var, Dict, point(VX, VY)),
  get_dict(VarX, Dict, point(VxX, VxY)),
  get_dict(VarY, Dict, point(VyX, VyY)),
  VX #= (VxX + VyX) div 2,
  VY #= (VxY + VyY) div 2.
  % only needed for part 2
  % VyX in 0..20000,
  % VyY in 0..20000.
  % VxX #= VX * 2 - VyX,
  % VxY #= VY * 2 - VyY,
  % VyX #= VX * 2 - VxX,
  % VyY #= VY * 2 - VxY.
post_constraint(Dict, c(Var, shift(VarX, DX, DY))) :-
  get_dict(Var, Dict, point(VX, VY)),
  get_dict(VarX, Dict, point(VxX, VxY)),
  VX #= VxX + DX,
  VY #= VxY + DY.
  % only needed for part 2
  % VxX #= VX - DX,
  % VxY #= VY - DY.

p1(Input, X, Y) :-
  solve(Input, 'SHOVEL', point(X, Y)).

% TODO:
p2(Input, X, Y) :-
  % X in 0..20000,
  % Y in 0..20000,
  solve(Input, 'X', point(X, Y)).
