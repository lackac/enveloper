defmodule EnveloperWeb.IncomeLive.Index do
  use EnveloperWeb, :live_view

  alias Enveloper.Finance

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Incomes
        <:actions>
          <.button variant="primary" navigate={~p"/incomes/new"}>
            <.icon name="hero-plus" /> New Income
          </.button>
        </:actions>
      </.header>

      <.table
        id="incomes"
        rows={@streams.incomes}
        row_click={fn {_id, income} -> JS.navigate(~p"/incomes/#{income}") end}
      >
        <:col :let={{_id, income}} label="Amount">{income.amount}</:col>
        <:col :let={{_id, income}} label="Description">{income.description}</:col>
        <:action :let={{_id, income}}>
          <div class="sr-only">
            <.link navigate={~p"/incomes/#{income}"}>Show</.link>
          </div>
          <.link navigate={~p"/incomes/#{income}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, income}}>
          <.link
            phx-click={JS.push("delete", value: %{id: income.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Finance.subscribe_incomes(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Incomes")
     |> stream(:incomes, list_incomes(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    income = Finance.get_income!(socket.assigns.current_scope, id)
    {:ok, _} = Finance.delete_income(socket.assigns.current_scope, income)

    {:noreply, stream_delete(socket, :incomes, income)}
  end

  @impl true
  def handle_info({type, %Enveloper.Finance.Income{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, stream(socket, :incomes, list_incomes(socket.assigns.current_scope), reset: true)}
  end

  defp list_incomes(current_scope) do
    Finance.list_incomes(current_scope)
  end
end
