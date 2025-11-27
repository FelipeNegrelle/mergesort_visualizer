defmodule MergesortVisualizer.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MergesortVisualizerWeb.Telemetry,
      MergesortVisualizer.Repo,
      {DNSCluster, query: Application.get_env(:mergesort_visualizer, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: MergesortVisualizer.PubSub},
      # Start a worker by calling: MergesortVisualizer.Worker.start_link(arg)
      # {MergesortVisualizer.Worker, arg},
      # Start to serve requests, typically the last entry
      MergesortVisualizerWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: MergesortVisualizer.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    MergesortVisualizerWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
