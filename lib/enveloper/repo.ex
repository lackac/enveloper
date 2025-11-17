defmodule Enveloper.Repo do
  use Ecto.Repo,
    otp_app: :enveloper,
    adapter: Ecto.Adapters.Postgres
end
