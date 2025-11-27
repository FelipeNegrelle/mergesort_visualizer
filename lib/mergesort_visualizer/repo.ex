defmodule MergesortVisualizer.Repo do
  use Ecto.Repo,
    otp_app: :mergesort_visualizer,
    adapter: Ecto.Adapters.Postgres
end
