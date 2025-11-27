defmodule MergesortVisualizerWeb.PageController do
  use MergesortVisualizerWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
