:- use_module(library(clpfd)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).

:- dynamic pos/3.
:- dynamic dimensions/2.

input(Lines) :- input(Lines, 'inputs/d09.txt').
input(Lines, Path) :-
  read_file_to_string(Path, Input0, []),
  string_concat(Input, "\n", Input0),
  split_string(Input, "\n", "", Lines),
  !.

recreate_db(Lines) :-
  retractall(pos(_, _, _)),
  retractall(dimensions(_, _)),
  length(Lines, Len),
  numlist(1, Len, RowIds),
  maplist(assert_line, Lines, RowIds),
  assertz(dimensions(Len, Len)).

assert_line(Line, RowId) :-
  string_chars(Line, Chars),
  length(Chars, Len),
  numlist(1, Len, ColIds),
  maplist(assert_pos(RowId), Chars, ColIds),
  !.

%% assert_pos(+RowId, +Trace, +ColId).
%  Asserts `pos(RowId, ColId, Trace)` fact as long as `Trace` is not `.`.
assert_pos(_, '.', _).
assert_pos(RowId, Trace, ColId) :-
  assertz(pos(RowId, ColId, Trace)).

%% coords(?RowId, ?ColId, ?Id).
%  `Id` is a single integer representation of position `(RowId, ColId)`.
%  Useful for storing logic variables associated with positions in dictionary,
%  since dicts only allow integer and atom keys.
%  The first two clauses are more efficient implementations for the two cases which we use often;
%  the third clause is generic and will cover those cases two, but it is slower.
coords(RowId, ColId, Id) :-
  var(Id),
  Id is RowId + ColId * 1000,
  !.
coords(RowId, ColId, Id) :-
  var(RowId),
  var(ColId),
  ColId is Id div 1000,
  RowId is Id - ColId * 1000,
  !.
coords(RowId, ColId, Id) :-
  dimensions(MaxRowId, MaxColId),
  RowId in 1..MaxRowId,
  ColId in 1..MaxColId,
  Id #= RowId + ColId * 1000.

%% code(?Trace, ?TraceCode).
%  Allows representing traces defined as characters `Trace` as `TraceCode`s
%  for compatibility with CLPFD.
code(Trace, TraceCode) :-
  nth1(TraceCode, ['|', '-', 'F', '7', 'L', 'J'], Trace),
  !.

%% unknown_trace(?RowId, ?ColId).
%  Holds if trace at position (RowId, ColId) is unknown.
unknown_trace(RowId, ColId) :-
  dimensions(MaxRowId, MaxColId),
  RowId in 1..MaxRowId,
  ColId in 1..MaxColId,
  label([RowId, ColId]),
  \+ pos(RowId, ColId, _).


%% traces_vars(-Dict).
%  Creates a finite-domain model with all constraints posted against variables in `Dict`.
%  The variables are indexed by their Ids which can be converted back and forth to RowId, ColId
%  with `coords/3`.
traces_vars(Dict) :-
  % create finite domain variables for each unknown trace constrained to the possible trace codes
  % and with applied row and column constraints
  findall(
    Id-TraceVar,
    (
      unknown_trace(RowId, ColId),
      coords(RowId, ColId, Id),
      TraceVar in 1..6,
      row_constraint(RowId, TraceVar),
      col_constraint(ColId, TraceVar)
    ),
    IdToTraceVars
  ),
  dict_pairs(Dict, traces, IdToTraceVars),
  apply_neighbour_constraints(Dict).

% for the given Dict of FD vars, apply all horizontal and vertical
% neighbour-based constraints
apply_neighbour_constraints(Dict) :-
  dict_keys(Dict, Ids),
  maplist(shared_edge_constraints(Dict), Ids),
  maplist(obstruction_constraint(Dict), Ids),
  findall(pos(RowId, ColId, Ch), (pos(RowId, ColId, Ch), Ch \== '#'), Known),
  maplist(known_constraint(Dict), Known).

% Check each shared edge once, from the left or top tile.
shared_edge_constraints(Dict, Id) :-
  coords(RowId, ColId, Id),
  get_dict(Id, Dict, Trace),
  RightCol is ColId + 1,
  BottomRow is RowId + 1,
  coords(RowId, RightCol, RightId),
  coords(BottomRow, ColId, BottomId),
  (
    get_dict(RightId, Dict, Right) ->
      trace_set(['-', 'F', 'L'], East),
      trace_set(['-', '7', 'J'], West),
      (Trace in_set East) #<==> (Right in_set West);
    true
  ),
  (
    get_dict(BottomId, Dict, Bottom) ->
      trace_set(['|', 'F', '7'], South),
      trace_set(['|', 'L', 'J'], North),
      (Trace in_set South) #<==> (Bottom in_set North);
    true
  ).


neighbours(RowId, ColId, TopRow, BottomRow, LeftCol, RightCol) :-
  TopRow is RowId - 1,
  BottomRow is RowId + 1,
  LeftCol is ColId - 1,
  RightCol is ColId + 1.

neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right) :-
  neighbours(RowId, ColId, TopRow, BottomRow, LeftCol, RightCol),
  coords(RowId, LeftCol, LeftId),
  coords(RowId, RightCol, RightId),
  coords(TopRow, ColId, TopId),
  coords(BottomRow, ColId, BottomId),
  (get_dict(LeftId, Dict, Left) -> true; Left = nil),
  (get_dict(RightId, Dict, Right) -> true; Right = nil),
  (get_dict(TopId, Dict, Top) -> true; Top = nil),
  (get_dict(BottomId, Dict, Bottom) -> true; Bottom = nil).


known_constraint(Dict, pos(RowId, ColId, '-')) :-
  neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right),
  trace_in(['F', 'L', '-'], Left),
  trace_in(['7', 'J', '-'], Right),
  trace_in(['L', 'J', '-'], Top),
  trace_in(['7', 'F', '-'], Bottom).

known_constraint(Dict, pos(RowId, ColId, '|')) :-
  neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right),
  trace_in(['7', 'J', '|'], Left),
  trace_in(['F', 'L', '|'], Right),
  trace_in(['F', '7', '|'], Top),
  trace_in(['L', 'J', '|'], Bottom).

known_constraint(Dict, pos(RowId, ColId, 'F')) :-
  neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right),
  trace_in(['7', 'J', '|'], Left),
  trace_in(['7', 'J', '-'], Right),
  trace_in(['L', 'J', '-'], Top),
  trace_in(['L', 'J', '|'], Bottom).

known_constraint(Dict, pos(RowId, ColId, '7')) :-
  neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right),
  trace_in(['F', 'L', '-'], Left),
  trace_in(['F', 'L', '|'], Right),
  trace_in(['L', 'J', '-'], Top),
  trace_in(['L', 'J', '|'], Bottom).

known_constraint(Dict, pos(RowId, ColId, 'L')) :-
  neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right),
  trace_in(['7', 'J', '|'], Left),
  trace_in(['7', 'J', '-'], Right),
  trace_in(['F', '7', '|'], Top),
  trace_in(['7', 'F', '-'], Bottom).

known_constraint(Dict, pos(RowId, ColId, 'J')) :-
  neighbours_in_dict(Dict, RowId, ColId, Top, Bottom, Left, Right),
  trace_in(['F', 'L', '-'], Left),
  trace_in(['F', 'L', '|'], Right),
  trace_in(['F', '7', '|'], Top),
  trace_in(['7', 'F', '-'], Bottom).

%% trace_set(+Chars, -Set).
%  Returns an FD `Set` for the given list of admissible `Chars`.
trace_set(Chars, Set) :-
  maplist(code, Chars, Codes),
  list_to_fdset(Codes, Set).

%% trace_in(+Chars, -Trace)
%  Constraints `Trace` FD variable to the traces in the list `Chars`.
%  If `Trace` is `nil`, does nothing and succeeds.
trace_in(_, Trace) :-
  Trace == nil,
  !.
trace_in(Chars, Trace) :-
  maplist(code, Chars, Codes),
  list_to_fdset(Codes, Set),
  Trace in_set Set.

% Applies row-based constraint on `Trace` FD variable.
row_constraint(RowId, Trace) :-
  dimensions(MaxRowId, _),
  (
    RowId == 1 -> trace_in(['-', 'F', '7'], Trace);
    RowId == MaxRowId -> trace_in(['-', 'L', 'J'], Trace);
    Trace in 1..6
  ).

% Applies col-based constraint on `Trace` FD variable.
col_constraint(ColId, Trace) :-
  dimensions(_, MaxColId),
  (
    ColId == 1 -> trace_in(['|', 'F', 'L'], Trace);
    ColId == MaxColId -> trace_in(['|', '7', 'J'], Trace);
    Trace in 1..6
  ).

% applies horizontal neighbour-based constraints to the FD variable
% in Dict under the key `Id`
horizontal_constraint(Dict, Id) :-
  dimensions(_, MaxColId),
  coords(RowId, ColId, Id),
  ColId > 1,
  ColId < MaxColId,
  LeftColId is ColId - 1,
  coords(RowId, LeftColId, LeftId),
  RightColId is ColId + 1,
  coords(RowId, RightColId, RightId),
  get_dict(LeftId, Dict, Left),
  get_dict(RightId, Dict, Right),
  get_dict(Id, Dict, Middle),
  horizontal_constraint(Left, Middle, Right).
% we should return true in case one of the conditions is violated still,
% since we don't want to fail maplist
horizontal_constraint(_, _).

horizontal_constraint(Left, Middle, Right) :-
  code('-', Dash),
  trace_set(['F', '-', 'L'], LeftCodes),
  trace_set(['7', '-', 'J'], RightCodes),
  (Left in_set LeftCodes #/\ Right in_set RightCodes) #==> (Middle #= Dash).

% applies vertical neighbour-based constraints to the FD variable
% in Dict under the key `Id`
vertical_constraint(Dict, Id) :-
  dimensions(MaxRowId, _),
  coords(RowId, ColId, Id),
  RowId > 1,
  RowId < MaxRowId,
  TopRowId is RowId - 1,
  coords(TopRowId, ColId, TopId),
  BottomRowId is RowId + 1,
  coords(BottomRowId, ColId, BottomId),
  get_dict(TopId, Dict, Top),
  get_dict(BottomId, Dict, Bottom),
  get_dict(Id, Dict, Middle),
  vertical_constraint(Top, Middle, Bottom).
vertical_constraint(_, _).

vertical_constraint(Top, Middle, Bottom) :-
  code('|', Pipe),
  trace_set(['F', '|', '7'], TopCodes),
  trace_set(['L', '|', 'J'], BottomCodes),
  (Top in_set TopCodes #/\ Bottom in_set BottomCodes) #==> (Middle #= Pipe).

obstruction_constraint(Dict, Id) :-
  get_dict(Id, Dict, Current),
  coords(RowId, ColId, Id),
  neighbours(RowId, ColId, Top, Bottom, Left, Right),
  trace_set(['F', 'L', '|'], LeftCodes),
  trace_set(['7', 'J', '|'], RightCodes),
  trace_set(['F', '7', '-'], TopCodes),
  trace_set(['L', 'J', '-'], BottomCodes),
  (
    pos(RowId, Left, '#') -> Current in_set LeftCodes;
    true
  ),
  (
    pos(RowId, Right, '#') -> Current in_set RightCodes;
    true
  ),
  (
    pos(Top, ColId, '#') -> Current in_set TopCodes;
    true
  ),
  (
    pos(Bottom, ColId, '#') -> Current in_set BottomCodes;
    true
  ).

solve(Dict) :-
  dict_pairs(Dict, _, Pairs),
  pairs_values(Pairs, Traces),
  label(Traces).

visualize(Dict) :-
  dimensions(MaxRowId, MaxColId),
  visualize(Dict, 1, 1, MaxRowId, MaxColId).

visualize(_, Row, _, MaxRow, _) :-
  Row > MaxRow,
  !.
visualize(Dict, Row, Col, MaxRow, MaxCol) :-
  Col > MaxCol,
  !,
  nl,
  NextRow is Row + 1,
  visualize(Dict, NextRow, 1, MaxRow, MaxCol).
visualize(Dict, Row, Col, MaxRow, MaxCol) :-
  coords(Row, Col, Id),
  (
    (get_dict(Id, Dict, Code), integer(Code), code(Trace, Code)) -> write(Trace);
    pos(Row, Col, Ch) -> write(Ch);
    write('.')
  ),
  NextCol is Col + 1,
  visualize(Dict, Row, NextCol, MaxRow, MaxCol).

% ?- traces_vars(Dict), visualize(Dict).

print_time(Time) :-
  traces_vars(Dict),
  !,
  findall(
    pos(RowId, ColId, Trace),
    (get_dict(Id, Dict, Code), integer(Code), code(Trace, Code), coords(RowId, ColId, Id)),
    DeducedPositions
  ),
  maplist(print_time, DeducedPositions, DeducedTimes),
  findall(
    pos(RowId, ColId, Trace),
    (pos(RowId, ColId, Trace), Trace \== '#'),
    KnownPositions
  ),
  maplist(print_time, KnownPositions, KnownTimes),
  append(DeducedTimes, KnownTimes, AllTimes),
  sum_list(AllTimes, Time).

print_time(pos(RowId, ColId, Trace), Time) :-
  print_time(Trace, TraceTime),
  print_time(RowId, ColId, PositionTime),
  Time is TraceTime * PositionTime.

% shape component
print_time('|', 2).
print_time('-', 3).
print_time('F', 5).
print_time('7', 7).
print_time('L', 11).
print_time('J', 13).

% position component
print_time(Row, Col, Time) :-
  Time is 1 + (Row - 1) + (Col - 1) * 1000.
