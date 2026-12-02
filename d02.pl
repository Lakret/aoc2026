% Here we are using a simple greedy algorithm for p2 and don't spend much time on optimizing,
% since the execution is already fast enough (10s of ms for each part).

:- use_module(library(clpfd)).
:- use_module(library(dicts)).
:- use_module(library(readutil)).

%% read_input(-Program).
read_input(Program) :-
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
  Steps #= Step + RemainingSteps,
  p1(Rest, End, RemainingSteps).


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

%% p2(+Program, -MaxSteps).
%  Returns the maximum number of steps `MaxSteps` achievable
%  by rearranging colors in the given `Program`.
p2(Program, MaxSteps) :- max_program(Program, _, MaxSteps).

:- begin_tests(d02).

% TODO:
% test(p1_example) :-
%   example_input(Ids),
%   p1(Ids, Ans),
%   assertion(Ans == 186276).

% test(p1) :-
%   input(Ids),
%   p1(Ids, Ans),
%   assertion(Ans == 392977760).

% test(p2_example) :-
%   example_input(Ids),
%   p2(Ids, Ans),
%   assertion(Ans == 193050).

% test(p2) :-
%   input(Ids),
%   p2(Ids, Ans),
%   assertion(Ans == 93999312).

:- end_tests(d02).
