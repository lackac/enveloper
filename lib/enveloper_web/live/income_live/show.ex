defmodule EnveloperWeb.IncomeLive.Show do
  use EnveloperWeb, :live_view

  alias Enveloper.Finance
  import EnveloperWeb.IncomeLive.Comps, only: [greet: 1]
  alias EnveloperWeb.IncomeLive.Other

  def some_function do
    greet(%{})
  end

  def a_button do
    button(%{})
  end

  def from_regular_elixir do
    Other.other(%{})
  end

  def bye(assigns) do
    ~H"""
    <div>Bye</div>
    """
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Income {@income.id}
        <.greet></.greet>
        <Other.other/>
        <.bye></.bye>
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
        <:item title="Available to Allocate">{@available_amount}</:item>
      </.list>

      <%= if @available_amount > 0 do %>
        <div>
          <.header>Allocate to Envelope</.header>
          <.form for={@form} id="allocation-form" phx-submit="save_allocation">
            <.input
              field={@form[:envelope_id]}
              type="select"
              label="Envelope"
              options={@envelope_options}
            />
            <.input
              field={@form[:amount]}
              type="number"
              label="Amount"
            />
            <div class="mt-4">
              <.button phx-disable-with="Allocating..." variant="primary">Allocate</.button>
            </div>
          </.form>
        </div>
      <% end %>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    scope = socket.assigns.current_scope

    if connected?(socket) do
      Finance.subscribe_incomes(scope)
    end

    income = Finance.get_income!(scope, id)

    {:ok,
     socket
     |> assign(:page_title, "Show Income")
     |> assign(:income, income)
     |> assign(:available_amount, Finance.available_income_amount(scope, income))
     |> assign(:form, to_form(Finance.Allocation.changeset(%Finance.Allocation{}, %{}, scope)))
     |> assign(:envelope_options, envelope_options(scope))}
  end

  defp envelope_options(scope) do
    Finance.list_envelopes(scope)
    |> Enum.map(fn e -> {e.name, e.id} end)
  end

  @impl true
  def handle_event("save_allocation", %{"allocation" => allocation_params}, socket) do
    allocation_params = Map.put(allocation_params, "income_id", socket.assigns.income.id)
    scope = socket.assigns.current_scope

    case Finance.create_allocation(scope, allocation_params) do
      {:ok, _allocation} ->
        income = Finance.get_income!(scope, socket.assigns.income.id)

        {:noreply,
         socket
         |> put_flash(:info, "Money allocated successfully")
         |> assign(:income, income)
         |> assign(:available_amount, Finance.available_income_amount(scope, income))
         |> assign(
           :form,
           to_form(Finance.Allocation.changeset(%Finance.Allocation{}, %{}, scope))
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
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
