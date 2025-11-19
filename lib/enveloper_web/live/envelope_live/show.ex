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
     |> assign(:envelope_balance, Finance.calculate_envelope_balance(scope, envelope.id))}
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
