defmodule EnveloperWeb.IncomeLive.Comps do
  use Phoenix.Component

  def greet(assigns) do
    ~H"""
    <div>Hello, #{assigns.name}!</div>
    """
  end
end
