:- use_module(library(clpfd)).
:- use_module(library(dcg/basics)).
:- use_module(library(dicts)).
:- use_module(library(ordsets)).

input(Input) :- phrase_from_file(edges(Input), 'inputs/d06.txt').

edges([]) --> eos, !.
edges(Edges) -->
  adjacency(AdjacentEdges),
  "\n",
  !,
  edges(Rest),
  { append(AdjacentEdges, Rest, Edges) }.

adjacency(Edges) -->
  integer(FromNode),
  "-",
  to_nodes(ToNodes),
  !,
  { as_edges(FromNode, ToNodes, Edges) }.

to_nodes([ToNode|Rest]) --> integer(ToNode), ",", !, to_nodes(Rest).
to_nodes([ToNode]) --> integer(ToNode).

as_edges(_, [], []).
as_edges(FromNode, [ToNode|Rest], [edge(FromNode, ToNode)|RestEdges]) :-
  as_edges(FromNode, Rest, RestEdges).

% to speed things up, let's define edges as dynamic predicate.
% we need to make it incremental to make sure that dependent tables
% will be updated if we assert/retract edges.
:- dynamic([edge/2], [incremental(true)]).

adjacent(X, Y) :- edge(X, Y).
adjacent(X, Y) :- edge(Y, X).

% another performance optimization - avoid recomputing adjacent_counts.
:- table adjacent_count(_, _) as incremental.

%% adjacent_count(+Node, -Count).
%  Returns a number of unique nodes adjacent to the current `Node`.
adjacent_count(X, Count) :-
  setof(Y, adjacent(X, Y), Ys),
  length(Ys, Count).

%% corner(?Node).
%  Checks that `Node` is in the corner of the grid.
corner(Node) :- adjacent_count(Node, 2).

%% side(?Node).
%  Checks that `Node` is on the side of the grid, but not in the corner.
side(Node) :- adjacent_count(Node, 3).

%% connected_through(+X, +Y, +AllowedSet, -Path).
%  Finds `Path` that connects nodes `X` and `Y` using only nodes in `AllowedSet`.
connected_through(X, X, _, [X]).
connected_through(X, Y, _, [X, Y]) :-
  X \= Y,
  adjacent(X, Y).
connected_through(X, Y, Allowed, [X | Path]) :-
  X \= Y,
  adjacent(X, Z),
  Z \= Y,
  ord_memberchk(Z, Allowed),
  ord_del_element(Allowed, Z, NewAllowed),
  connected_through(Z, Y, NewAllowed, Path).

%% all_on_one_side(-Nodes).
%  Finds `Nodes` that are all located on one arbitrary side of the grid.
%  Such a list of nodes will start and end with corner nodes and all nodes in the middle
%  will be nodes on the side of the grid.
all_on_one_side(Nodes) :-
  setof(Node, side(Node), SideNodes),
  !,
  corner(X),
  corner(Y),
  X \= Y,
  connected_through(X, Y, SideNodes, Nodes).

%% grid(-Grid).
%  Assigns coordinates for each node on the grid.
%  The grid is returned as a list of `cell(X, Y, Node)` terms.
grid(Grid) :-
  % We start by finding one side of the grid, ...
  all_on_one_side(Row),
  !,
  grid(Row, 0, [], [], Grid).

% ... and then we expand recursively only selecting nodes that are directly adjacent to the current row
% and not yet seen, creating the NextRow. If no nodes are found, we are done and the Grid is a result of
% appending the current row to the accumulated rows.
% If we did find a new row, we increment the Y coordinate, append the current row to the accumulator,
% and recurse.
grid(Row, Y, Seen, Acc, Grid) :-
  findall(cell(X, Y, Node), nth0(X, Row, Node), RowGrid),
  sort(Row, SortedRowNodes),
  ord_union(SortedRowNodes, Seen, NewSeen),
  findall(
    NextNode,
    (member(Node, Row), adjacent(Node, NextNode), \+ord_memberchk(NextNode, NewSeen)),
    NextRow
  ),
  (
    NextRow = [] ->
      append(Acc, RowGrid, Grid);
      (
        NewY is Y + 1,
        append(Acc, RowGrid, NewAcc),
        grid(NextRow, NewY, NewSeen, NewAcc, Grid)
      )
  ).

%% update_db(+Input).
%  Updates the knowledge base with the `edge(X, Y)` taken from `Input`.
update_db(Input) :-
  retractall(edge(_, _)),
  forall(member(X, Input), assertz(X)).

p1(Input, CentralNode) :-
  update_db(Input),
  grid(Grid),
  aggregate_all(max(X)-max(Y), member(cell(X, Y, _), Grid), MaxX-MaxY),
  CentralX is MaxX div 2,
  CentralY is MaxY div 2,
  member(cell(CentralX, CentralY, CentralNode), Grid),
  !.

% for part 2 we just use CLPFD to solve the `orientation/5` argument.
% swapping, negating, and shifting X and Y is enough to express all possible alternative coordinates.
translate_coords(Grid, Anchors, orientation(DeltaX, DeltaY, XSign, YSign, Swap)) :-
  [XSign, YSign] ins -1 \/ 1,
  member(Swap, [noswap, swap]),
  maplist(translate_cell(Grid, orientation(DeltaX, DeltaY, XSign, YSign, Swap)), Anchors).

translate_cell(Grid, orientation(DeltaX, DeltaY, XSign, YSign, Swap), cell(X, Y, Id)) :-
  memberchk(cell(PrevX, PrevY, Id), Grid),
  orient_coords(Swap, PrevX, PrevY, OrientedX, OrientedY),
  X #= XSign * OrientedX + DeltaX,
  Y #= YSign * OrientedY + DeltaY.

orient_coords(noswap, X, Y, X, Y).
orient_coords(swap, X, Y, Y, X).

p2(Input, X, Y) :-
  update_db(Input),
  grid(Grid),
  Anchors = [cell(47, 30, 1), cell(29, 59, 2), cell(56, 35, 3)],
  translate_coords(Grid, Anchors, Orientation),
  !,
  translate_cell(Grid, Orientation, cell(X, Y, 2026)).
