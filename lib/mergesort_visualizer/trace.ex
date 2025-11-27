defmodule MergesortVisualizer.Trace do
  @moduledoc """
  Represents a trace (binary tree) of mergesort execution.
  
  Based on Figure 3 from the paper "A Bargain for Mergesorts".
  A trace reflects the divide-and-conquer structure where:
  - Leaves represent singleton lists
  - Internal nodes represent merge operations
  """
  
  # @type t :: leaf(any()) | node(t(), t())
  @type leaf(a) :: {:leaf, a}
  @type node(t) :: {:node, t, t}
  
  @doc """
  Creates a leaf node (singleton list).
  """
  def leaf(value), do: {:leaf, value}
  
  @doc """
  Creates an internal node (merge operation).
  """
  def node(left, right), do: {:node, left, right}
  
  @doc """
  Calculates the height of a trace tree.
  """
  def height({:leaf, _}), do: 0
  def height({:node, left, right}) do
    1 + max(height(left), height(right))
  end
  
  @doc """
  Counts total merge operations in the trace.
  """
  def merge_count({:leaf, _}), do: 0
  def merge_count({:node, left, right}) do
    1 + merge_count(left) + merge_count(right)
  end
  
  @doc """
  Flattens a trace back into a list (for verification).
  """
  def flatten({:leaf, value}), do: [value]
  def flatten({:node, left, right}) do
    flatten(left) ++ flatten(right)
  end
  
  @doc """
  Converts trace to a tree representation for visualization.
  Maps each node to {value, level, position}.
  """
  def to_tree_positions(trace) do
    do_positions(trace, 0, 0, 1)
  end
  
  defp do_positions({:leaf, value}, level, position, _width) do
    [{:leaf, value, level, position}]
  end
  
  defp do_positions({:node, left, right}, level, position, width) do
    left_width = width / 2
    right_width = width / 2
    
    left_pos = position - width / 4
    right_pos = position + width / 4
    
    [
      {:node, level, position} |
      do_positions(left, level + 1, left_pos, left_width) ++
      do_positions(right, level + 1, right_pos, right_width)
    ]
  end
end
