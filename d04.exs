# Load into iex with `c("d04.exs")` if you want to try it interactively.
defmodule D04 do
  @spec read_input() :: String.t()
  def read_input(), do: File.read!("inputs/d04.txt") |> String.trim()

  def parse_p1(input) when is_binary(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.graphemes/1)
  end

  def parse_p2(input) when is_binary(input) do
    input
    |> String.replace("\n", "")
    |> String.graphemes()
  end

  def p1(), do: read_input() |> parse_p1() |> Enum.map(&min_instructions/1) |> Enum.sum()
  def p2(), do: read_input() |> parse_p2() |> min_instructions()

  def min_instructions(barcode) when is_list(barcode) do
    1..length(barcode)
    |> Enum.find(&repetition_of_length(barcode, &1))
  end

  @doc """
  Returns a common pattern among the chunks of length `n` in `barcode` if it can be found.
  If a contradiction is found, returns `nil`.
  """
  def repetition_of_length(barcode, n) when is_list(barcode) and is_integer(n) do
    Stream.chunk_every(barcode, n)
    |> Enum.reduce_while(
      List.duplicate("?", n),
      fn chunk, acc ->
        case unify(chunk, acc) do
          nil -> {:halt, nil}
          new_acc -> {:cont, new_acc}
        end
      end
    )
  end

  def unify(pat1, pat2) when is_list(pat1) and is_list(pat2) do
    with pat3 when is_list(pat3) <- unify(pat1, pat2, []) do
      Enum.reverse(pat3)
    end
  end

  defp unify([], _, acc), do: acc

  defp unify([h1 | pat1], [h2 | pat2], acc) do
    case unify_char(h1, h2) do
      nil -> nil
      h3 -> unify(pat1, pat2, [h3 | acc])
    end
  end

  def unify_char(ch1, ch2) when ch1 == ch2, do: ch1
  def unify_char("?", ch2), do: ch2
  def unify_char(ch1, "?"), do: ch1
  def unify_char(_, _), do: nil
end

import ExUnit.Assertions

{time1, p1_ans} = :timer.tc(fn -> D04.p1() end)
assert p1_ans == 7928
IO.puts("P1: #{p1_ans}. (#{time1 / 1000} ms)")

{time2, p2_ans} = :timer.tc(fn -> D04.p2() end)
assert p2_ans == 1844
IO.puts("P2: #{p2_ans}. (#{time2 / 1000} ms)")
