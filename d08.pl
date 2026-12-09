:- use_module(library(clpfd)).

%% take(?List0, ?StartIdx, ?Length, ?List).
%  `List` is a sub-list of `List0` starting at index `StartIdx` (zero-indexed)
%  of length `Length`.
take(List0, 0, Length, List) :-
  append(List, _, List0),
  length(List, Length),
  !.
take([_|List0], StartIdx, Length, List) :-
  NewIdx #= StartIdx - 1,
  take(List0, NewIdx, Length, List).

build_pwd(Current, _, TargetLen, Current) :-
  length(Current, CurrentLength),
  CurrentLength #>= TargetLen.
build_pwd(Current0, Step, TargetLen, Res) :-
  Start #= Step - 1,
  take(Current0, Start, Step, Chunk0),
  reverse(Chunk0, Chunk),
  append(Current0, Chunk, Current),
  NextStep #= Step + 1,
  build_pwd(Current, NextStep, TargetLen, Res).

p1(Seed, PwdStart0, PwdLength, Pwd) :-
  PwdStart #= PwdStart0 - 1,
  TargetLen #= PwdStart + PwdLength,
  build_pwd(Seed, 1, TargetLen, Str),
  take(Str, PwdStart, PwdLength, Pwd).

% ?- atom_chars(abcde, Seed), p1(Seed, 60, 8, Pwd).
% ?- atom_chars(qkbfmvhp, Seed), p1(Seed, 1453, 16, Pwd), atom_chars(PwdAtom, Pwd).