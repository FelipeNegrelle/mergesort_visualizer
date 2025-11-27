defmodule MergesortVisualizer.Mergesort.BottomUp do
  @moduledoc """
  Bottom-up mergesort implementation that builds execution traces.
  
  Based on Figure 2b from the paper.
  Starts with singleton lists and merges adjacent pairs.
  """
  
  alias MergesortVisualizer.Trace
  
  @doc """
  Sorts a list and returns both the sorted list and its trace.
  """
  def sort_with_trace([]), do: {[], nil}
  def sort_with_trace(list) do
    # Start with singleton traces
    traces = Enum.map(list, &{[&1], Trace.leaf(&1)})
    merge_all(traces)
  end
  
  defp merge_all([]), do: {[], nil}
  defp merge_all([{sorted, trace}]), do: {sorted, trace}
  defp merge_all(traces) do
    traces
    |> merge_pairs()
    |> merge_all()
  end
  
  defp merge_pairs([]), do: []
  defp merge_pairs([x]), do: [x]
  defp merge_pairs([{a_list, a_trace}, {b_list, b_trace} | rest]) do
    merged_list = merge(a_list, b_list)
    merged_trace = Trace.node(a_trace, b_trace)
    [{merged_list, merged_trace} | merge_pairs(rest)]
  end
  
  @doc """
  Standard merge function.
  """
  def merge([], ys), do: ys
  def merge(xs, []), do: xs
  def merge([x | xs] = left, [y | ys] = right) do
    if x <= y do
      [x | merge(xs, right)]
    else
      [y | merge(left, ys)]
    end
  end
  
  @doc """
  Returns step-by-step execution for visualization.
  """
  def sort_with_steps(list) do
    traces = Enum.map(list, &{[&1], Trace.leaf(&1)})
    do_merge_steps(traces, [{:initial, list, traces}])
  end
  
  defp do_merge_steps([{sorted, trace}], acc) do
    Enum.reverse([{:done, sorted, trace} | acc])
  end
  
  defp do_merge_steps(traces, acc) do
    merged = merge_pairs(traces)
    step = {:merge_level, merged}
    do_merge_steps(merged, [step | acc])
  end
end
