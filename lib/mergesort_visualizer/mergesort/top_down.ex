defmodule MergesortVisualizer.Mergesort.TopDown do
  @moduledoc """
  Top-down mergesort implementation that builds execution traces.
  
  Based on Figure 2a from the paper.
  Divides input into two halves of roughly equal size.
  """
  
  alias MergesortVisualizer.Trace
  
  @doc """
  Sorts a list and returns both the sorted list and its trace.
  """
  def sort_with_trace([]), do: {[], nil}
  def sort_with_trace([x]), do: {[x], Trace.leaf(x)}
  
  def sort_with_trace(list) do
    k = div(length(list), 2)
    {left, right} = Enum.split(list, k)
    
    {sorted_left, trace_left} = sort_with_trace(left)
    {sorted_right, trace_right} = sort_with_trace(right)
    
    sorted = merge(sorted_left, sorted_right)
    trace = Trace.node(trace_left, trace_right)
    
    {sorted, trace}
  end
  
  @doc """
  Standard merge function (non-tail-recursive).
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
    do_sort_steps(list, [])
  end
  
  defp do_sort_steps([], acc), do: Enum.reverse([{:done, [], nil} | acc])
  defp do_sort_steps([x], acc), do: Enum.reverse([{:done, [x], Trace.leaf(x)} | acc])
  
  defp do_sort_steps(list, acc) do
    k = div(length(list), 2)
    {left, right} = Enum.split(list, k)
    
    step = {:split, list, left, right}
    acc = [step | acc]
    
    {sorted_left, trace_left} = sort_with_trace(left)
    {sorted_right, trace_right} = sort_with_trace(right)
    
    sorted = merge(sorted_left, sorted_right)
    trace = Trace.node(trace_left, trace_right)
    
    Enum.reverse([{:merge, sorted, trace} | acc])
  end
end
