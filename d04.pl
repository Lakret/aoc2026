% The key idea is to split the given barcode in chunks of length N
% and check if all chunks can be unified with each other. If that holds, we found our instructions length.
% To solve the task, we just need to test all Ns between 1 and length of the barcode. This ends up being O(N^2).
% If we were to use the built-in DFS to search for each char, we would end up with complexity O(7^N),
% which would never terminate.
:- use_module(library(clpfd)).
:- use_module(library(readutil)).

input(Input) :-
  read_file_to_string('inputs/d04.txt', Input0, []),
  string_concat(Input, "\n", Input0).

barcodes(Input, Barcodes) :-
  split_string(Input, "\n", "", Lines),
  maplist(string_chars, Lines, Barcodes).

single_barcode(Input, Barcode) :-
  string_chars(Input, Chars0),
  exclude(=('\n'), Chars0, Barcode).

p1(Input, Ans) :-
  barcodes(Input, Barcodes),
  !,
  maplist(min_print_instructions, Barcodes, Ns),
  sum_list(Ns, Ans).

p2(Input, Ans) :-
  single_barcode(Input, Barcode),
  !,
  min_print_instructions(Barcode, Ans).

%% min_print_instructions(+Barcode, -N).
%  `N` is the minimum number of instructions (i.e. length of the repeated pattern)
%  for the given `Barcode`.
min_print_instructions(Barcode, N) :-
  length(Barcode, Len),
  between(1, Len, N),
  test_pattern_length(Barcode, N),
  !.

test_pattern_length(Barcode, N) :-
  chunks(Barcode, N, Chunks),
  !,
  all_consistent(Chunks, _Unified).

%% all_consistent(+Barcodes, -Unified)
%  Ensures that all barcodes in `Barcodes` can be unified
%  into a shared barcode pattern `Unified`.
all_consistent([First | Rest], Unified) :-
  foldl(unifies, Rest, First, Unified).

%% unifies(+Barcode1, ?Barcode2, ?Barcode3).
%  Checks if Barcode1 and Barcode2 unify with Barcode3.
unifies([], Tail, Tail).
unifies([H1 | Pat1], [H2 | Pat2],  [H3 | Pat3]) :-
  unify_char(H1, H2, H3),
  unifies(Pat1, Pat2, Pat3).

%% unify_char(?Ch1, ?Ch2, ?Ch3).
%  Checks if the two given barcode characters unify with the third.
%  '?' always unifies with everything, other characters are distinct.
unify_char(C, C, C) :- !.
unify_char('?', C, C) :- !.
unify_char(C, '?', C) :- !.
unify_char(_, _, _) :- fail.

%% chunks(?List, ?N, ?Chunks).
%  Splits `List` into chunks of size `N` unified with a list of lists `Chunks`.
%  Allows for the last chunk to be shorter than the rest.
chunks(List, N, Chunks) :-
  phrase(chunks(N, Chunks), List).

chunks(_, []) --> [].
chunks(N, [Chunk|Rest]) -->
  { length(Chunk, N) },
  Chunk,
  !,
  chunks(N, Rest).
% allow a shorter final chunk
chunks(N, [Chunk]) -->
  {
    length(Chunk, Len),
    Len #< N,
    Len #> 0
  },
  Chunk.
