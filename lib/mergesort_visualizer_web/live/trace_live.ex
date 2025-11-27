defmodule MergesortVisualizerWeb.TraceLive do
  use MergesortVisualizerWeb, :live_view
  
  alias MergesortVisualizer.Mergesort.{TopDown, BottomUp}
  alias MergesortVisualizer.Trace
  
  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:input_list, "7,6,2,4,3,8,1,5,0,9")
     |> assign(:algorithm, :top_down)
     |> assign(:sorted_list, nil)
     |> assign(:trace, nil)
     |> assign(:steps, [])
     |> assign(:current_step, 0)
     |> assign(:animating, false)}
  end
  
  @impl true
  def handle_event("sort", %{"input" => input, "algorithm" => algo}, socket) do
    list = parse_input(input)
    algorithm = String.to_atom(algo)
    
    {sorted, trace} = case algorithm do
      :top_down -> TopDown.sort_with_trace(list)
      :bottom_up -> BottomUp.sort_with_trace(list)
    end
    
    steps = case algorithm do
      :top_down -> TopDown.sort_with_steps(list)
      :bottom_up -> BottomUp.sort_with_steps(list)
    end
    
    {:noreply,
     socket
     |> assign(:algorithm, algorithm)
     |> assign(:sorted_list, sorted)
     |> assign(:trace, trace)
     |> assign(:steps, steps)
     |> assign(:current_step, 0)}
  end
  
  @impl true
  def handle_event("next_step", _, socket) do
    current = socket.assigns.current_step
    max_steps = length(socket.assigns.steps) - 1
    
    new_step = min(current + 1, max_steps)
    
    {:noreply, assign(socket, :current_step, new_step)}
  end
  
  @impl true
  def handle_event("prev_step", _, socket) do
    current = socket.assigns.current_step
    new_step = max(current - 1, 0)
    
    {:noreply, assign(socket, :current_step, new_step)}
  end
  
  @impl true
  def handle_event("animate", _, socket) do
    if socket.assigns.animating do
      {:noreply, assign(socket, :animating, false)}
    else
      send(self(), :animate_step)
      {:noreply, assign(socket, :animating, true)}
    end
  end
  
  @impl true
  def handle_info(:animate_step, socket) do
    if socket.assigns.animating do
      current = socket.assigns.current_step
      max_steps = length(socket.assigns.steps) - 1
      
      if current < max_steps do
        Process.send_after(self(), :animate_step, 1000)
        {:noreply, assign(socket, :current_step, current + 1)}
      else
        {:noreply, assign(socket, :animating, false)}
      end
    else
      {:noreply, socket}
    end
  end
  
  defp parse_input(input) do
    input
    |> String.split(",")
    |> Enum.map(&String.trim/1)
    |> Enum.map(&String.to_integer/1)
  end
  
  @impl true
  def render(assigns) do
    ~H"""
    <div class="container mx-auto p-8">
      <h1 class="text-4xl font-bold mb-8">MergeSort Trace Visualizer</h1>
      
      <div class="mb-8 p-6 bg-gray-100 rounded-lg">
        <form phx-submit="sort">
          <div class="mb-4">
            <label class="block text-sm font-medium mb-2">Input List (comma-separated)</label>
            <input
              type="text"
              name="input"
              value={@input_list}
              class="w-full p-2 border rounded"
              placeholder="7,6,2,4,3,8,1,5,0,9"
            />
          </div>
          
          <div class="mb-4">
            <label class="block text-sm font-medium mb-2">Algorithm</label>
            <select name="algorithm" class="w-full p-2 border rounded">
              <option value="top_down" selected={@algorithm == :top_down}>Top-Down</option>
              <option value="bottom_up" selected={@algorithm == :bottom_up}>Bottom-Up</option>
            </select>
          </div>
          
          <button type="submit" class="bg-blue-500 text-white px-6 py-2 rounded hover:bg-blue-600">
            Sort & Visualize
          </button>
        </form>
      </div>
      
      <%= if @trace do %>
        <div class="mb-8">
          <h2 class="text-2xl font-bold mb-4">Results</h2>
          <div class="grid grid-cols-2 gap-4">
            <div class="p-4 bg-white rounded shadow">
              <h3 class="font-semibold mb-2">Original List</h3>
              <code class="text-lg"><%= @input_list %></code>
            </div>
            <div class="p-4 bg-green-50 rounded shadow">
              <h3 class="font-semibold mb-2">Sorted List</h3>
              <code class="text-lg"><%= Enum.join(@sorted_list, ", ") %></code>
            </div>
          </div>
          
          <div class="mt-4 grid grid-cols-2 gap-4">
            <div class="p-4 bg-white rounded shadow">
              <h3 class="font-semibold mb-2">Tree Height</h3>
              <span class="text-3xl font-bold"><%= Trace.height(@trace) %></span>
            </div>
            <div class="p-4 bg-white rounded shadow">
              <h3 class="font-semibold mb-2">Merge Operations</h3>
              <span class="text-3xl font-bold"><%= Trace.merge_count(@trace) %></span>
            </div>
          </div>
        </div>
        
        <div class="mb-8">
          <h2 class="text-2xl font-bold mb-4">Execution Trace</h2>
          
          <div class="mb-4 flex gap-2">
            <button
              phx-click="prev_step"
              disabled={@current_step == 0}
              class="bg-gray-500 text-white px-4 py-2 rounded hover:bg-gray-600 disabled:opacity-50"
            >
              ← Previous
            </button>
            
            <button
              phx-click="next_step"
              disabled={@current_step == length(@steps) - 1}
              class="bg-gray-500 text-white px-4 py-2 rounded hover:bg-gray-600 disabled:opacity-50"
            >
              Next →
            </button>
            
            <button
              phx-click="animate"
              class={"px-4 py-2 rounded #{if @animating, do: "bg-red-500 hover:bg-red-600", else: "bg-green-500 hover:bg-green-600"} text-white"}
            >
              <%= if @animating, do: "⏸ Pause", else: "▶ Animate" %>
            </button>
            
            <span class="ml-auto self-center text-gray-600">
              Step <%= @current_step + 1 %> of <%= length(@steps) %>
            </span>
          </div>
          
          <div class="p-6 bg-white rounded shadow">
            <%= render_trace_svg(@trace, @algorithm) %>
          </div>
        </div>
      <% end %>
    </div>
    """
  end
  
  defp render_trace_svg(nil, _), do: ""
  defp render_trace_svg(trace, algorithm) do
    positions = Trace.to_tree_positions(trace)
    height = Trace.height(trace)
    
    # SVG dimensions
    width = 800
    height_px = (height + 1) * 80
    
    assigns = %{
      width: width,
      height: height_px,
      positions: positions,
      algorithm: algorithm
    }
    
    ~H"""
    <svg width={@width} height={@height} viewBox={"0 0 #{@width} #{@height}"}>
      <%= for pos <- @positions do %>
        <%= case pos do %>
          <% {:leaf, value, level, position} -> %>
            <circle
              cx={400 + position * 300}
              cy={level * 80 + 40}
              r="20"
              fill="#4ade80"
              stroke="#166534"
              stroke-width="2"
            />
            <text
              x={400 + position * 300}
              y={level * 80 + 45}
              text-anchor="middle"
              font-size="14"
              font-weight="bold"
            >
              <%= value %>
            </text>
          
          <% {:node, level, position} -> %>
            <circle
              cx={400 + position * 300}
              cy={level * 80 + 40}
              r="15"
              fill="#60a5fa"
              stroke="#1e40af"
              stroke-width="2"
            />
            <text
              x={400 + position * 300}
              y={level * 80 + 45}
              text-anchor="middle"
              font-size="12"
            >
              ∧
            </text>
        <% end %>
      <% end %>
    </svg>
    """
  end
end
