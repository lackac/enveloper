defmodule EnveloperWeb.PageController do
  use EnveloperWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
