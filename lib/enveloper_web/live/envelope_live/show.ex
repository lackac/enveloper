defmodule EnveloperWeb.EnvelopeLive.Show do
  use EnveloperWeb, :live_view

  alias Enveloper.Finance

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Envelope {@envelope.id}
        <:subtitle>This is a envelope record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/envelopes"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/envelopes/#{@envelope}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit envelope
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@envelope.name}</:item>
        <:item title="Balance">{@envelope_balance}</:item>
      </.list>

      <%= if @envelope_balance > 0 do %>
        <div>
          <.header>Record Spending</.header>
          <.form for={@form} id="spending-form" phx-submit="save_spending">
            <.input
              field={@form[:description]}
              type="text"
              label="Description"
            />
            <.input
              field={@form[:amount]}
              type="number"
              label="Amount"
            />
            <div>
              <.button phx-disable-with="Spending..." variant="primary">Spend</.button>
            </div>
          </.form>
        </div>
      <% end %>

      <div>
        <.header>
          Spending History
        </.header>

        <.table id="spendings" rows={@spendings}>
          <:col :let={spending} label="Description">{spending.description || "-"}</:col>
          <:col :let={spending} label="Amount">{spending.amount}</:col>
          <:col :let={spending} label="Date">{Calendar.strftime(spending.inserted_at, "%c")}</:col>
        </.table>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    scope = socket.assigns.current_scope

    if connected?(socket) do
      Finance.subscribe_envelopes(scope)
    end

    envelope = Finance.get_envelope!(scope, id)

    {:ok,
     socket
     |> assign(:page_title, "Show Envelope")
     |> assign(:envelope, envelope)
     |> assign(:envelope_balance, Finance.calculate_envelope_balance(scope, envelope.id))
     |> assign(:form, to_form(Finance.Spending.changeset(%Finance.Spending{}, %{}, scope)))
     |> assign(:spendings, Finance.list_spendings_for_envelope(scope, envelope.id))}
  end

  @impl true
  def handle_event("save_spending", %{"spending" => spending_params}, socket) do
    spending_params = Map.put(spending_params, "envelope_id", socket.assigns.envelope.id)
    scope = socket.assigns.current_scope

    case Finance.create_spending(scope, spending_params) do
      {:ok, _spending} ->
        envelope = Finance.get_envelope!(scope, socket.assigns.envelope.id)

        {:noreply,
         socket
         |> put_flash(:info, "Spending recorded successfully")
         |> assign(:envelope, envelope)
         |> assign(:envelope_balance, Finance.calculate_envelope_balance(scope, envelope.id))
         |> assign(
           :form,
           to_form(Finance.Spending.changeset(%Finance.Spending{}, %{}, scope))
         )
         |> assign(:spendings, Finance.list_spendings_for_envelope(scope, envelope.id))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  @impl true
  def handle_info(
        {:updated, %Enveloper.Finance.Envelope{id: id} = envelope},
        %{assigns: %{envelope: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :envelope, envelope)}
  end

  def handle_info(
        {:deleted, %Enveloper.Finance.Envelope{id: id}},
        %{assigns: %{envelope: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current envelope was deleted.")
     |> push_navigate(to: ~p"/envelopes")}
  end

  def handle_info({type, %Enveloper.Finance.Envelope{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end
end
