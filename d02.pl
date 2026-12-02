% Here we are using a simple greedy algorithm for p2 and don't spend much time on optimizing,
% since the execution is already fast enough (10s of ms for each part).

:- use_module(library(clpfd)).
:- use_module(library(dicts)).
:- use_module(library(readutil)).

%% input(-Program).
input(Program) :-
  read_file_to_string('inputs/d02.txt', Line, []),
  split_string(Line, "", "\n", [ProgramStr]),
  string_chars(ProgramStr, Program).

% Part 1

%% pos(?Color, ?Pos)
%  Assign a positive integer position to each color in the order of waypoints.
pos(r, 0).
pos(o, 1).
pos(y, 2).
pos(g, 3).
pos(b, 4).
pos(v, 5).

%% step(?Start, ?End, ?Steps).
%  `Steps` is the number of steps we need to get from `Start` to `End` color.
step(Start, End, Steps) :-
  pos(Start, StartPos),
  pos(End, EndPos),
  (
    StartPos #< EndPos ->
      Steps #= EndPos - StartPos;
      Steps #= 6 - StartPos + EndPos
  ).


%% p1(+Program, -Steps).
%  The total number of `Steps` that the robot will walk due to the `Program`.
p1(Program, Steps) :- p1(Program, r, Steps).

p1([], _, 0).
p1([End | Rest], Start, Steps) :-
  step(Start, End, Step),
  p1(Rest, End, RemainingSteps),
  Steps #= Step + RemainingSteps.

% Part 2

%% colors_dict(+Program, -Dict).
%  `Dict` is a dictionary with counts for each color in `Program`.
colors_dict(Program, Dict) :-
  phrase(colors_count_, Program, Counts),
  dict_pairs(Dict, colors, Counts).

colors_count_ --> msort, clumped.

%% max_program(+OldProgram, -Program, -Steps)
%  Find a `Program` that maximizes the number of `Steps`
%  the robot walks by using colors from `OldProgram`.
max_program(OldProgram, Program, Steps) :-
  colors_dict(OldProgram, Colors),
  max_program_(Colors, r, Program, Steps).

max_program_(colors{}, _, [], 0).
max_program_(Colors, Pos, [Color | Rest], Steps) :-
  dict_keys(Colors, AvailableColors),
  % find the maximum Color assignment
  aggregate_all(
    max(Step, Color),
    (
      member(Color, AvailableColors),
      step(Pos, Color, Step)
    ),
    max(Step, Color)
  ),
  NewColorCount #= Colors.Color - 1,
  (
    NewColorCount #= 0 ->
      del_dict(Color, Colors, 1, NewColors);
      NewColors = Colors.put(Color, NewColorCount)
  ),
  max_program_(NewColors, Color, Rest, RemainingSteps),
  Steps #= RemainingSteps + Step.

max_program2(OldProgram, Program, Steps) :-
  findall(
    Color,
    (
      member(Color, [r, v, b, g, y, o]),
      member(Color, OldProgram)
    ),
    Program
  ),
  p1(Program, Steps).

% even faster way to do it is by observing that there is an optimal order of choosing colors,
% by choosing a color that is available and repeating that color until we exhaust it,
% we get the maximum amount of steps between two colors when those colors are identical - the full circle, 6.
% so we get roughly:
%   x colors with non-zero counts
%   always switch colors in decreasing Pos in pos(Color, Pos) order:  [r, v, b, g, y, o]
%   for color in [r, v, b, g, y, o]:
%     res += 6 * count(color, OldProgram) + step(prev_color, color)
%     prev_color = color
%


%% p2(+Program, -MaxSteps).
%  Returns the maximum number of steps `MaxSteps` achievable
%  by rearranging colors in the given `Program`.
p2(Program, MaxSteps) :- max_program(Program, _, MaxSteps).

:- begin_tests(d02).

test(p1_example) :-
  p1([o, b, b, v, b], Ans1),
  assertion(Ans1 == 16),
  p1([r, o, y, g, b, v], Ans2),
  assertion(Ans2 == 11),
  p1([v, b, g, y, o, r], Ans3),
  assertion(Ans3 == 30),
  p1([v, v, v, v, v, v], Ans4),
  assertion(Ans4 == 35).

test(p1) :-
  input(Program),
  p1(Program, Ans),
  assertion(Ans == 3880).

test(p2_example, [nondet]) :-
  p2([r, y, b, r, y, b], Ans1),
  assertion(Ans1 == 32),
  p2([v, r, v, b, v, g], Ans2),
  assertion(Ans2 == 33),
  p2([g, r, o, o, v, y, y, o, y, o], Ans3),
  assertion(Ans3 == 55),
  p2([r, o, y, g, b, v, r, o, y, g, b, v, r, o, y, g, b, v], Ans4),
  assertion(Ans4 == 103).

test(p2, [nondet]) :-
  input(Program),
  p2(Program, Ans),
  assertion(Ans == 6391).

:- end_tests(d02).
