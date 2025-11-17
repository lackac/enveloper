defmodule Enveloper.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      EnveloperWeb.Telemetry,
      Enveloper.Repo,
      {DNSCluster, query: Application.get_env(:enveloper, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Enveloper.PubSub},
      # Start a worker by calling: Enveloper.Worker.start_link(arg)
      # {Enveloper.Worker, arg},
      # Start to serve requests, typically the last entry
      EnveloperWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Enveloper.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    EnveloperWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
