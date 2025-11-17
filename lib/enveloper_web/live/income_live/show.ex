defmodule EnveloperWeb.IncomeLive.Show do
  use EnveloperWeb, :live_view

  alias Enveloper.Finance

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Income {@income.id}
        <:subtitle>This is a income record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/incomes"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/incomes/#{@income}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit income
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Amount">{@income.amount}</:item>
        <:item title="Description">{@income.description}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Finance.subscribe_incomes(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Show Income")
     |> assign(:income, Finance.get_income!(socket.assigns.current_scope, id))}
  end

  @impl true
  def handle_info(
        {:updated, %Enveloper.Finance.Income{id: id} = income},
        %{assigns: %{income: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :income, income)}
  end

  def handle_info(
        {:deleted, %Enveloper.Finance.Income{id: id}},
        %{assigns: %{income: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current income was deleted.")
     |> push_navigate(to: ~p"/incomes")}
  end

  def handle_info({type, %Enveloper.Finance.Income{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
