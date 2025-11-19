defmodule EnveloperWeb.EnvelopeLive.Index do
  use EnveloperWeb, :live_view

  alias Enveloper.Finance

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Listing Envelopes
        <:actions>
          <.button variant="primary" navigate={~p"/envelopes/new"}>
            <.icon name="hero-plus" /> New Envelope
          </.button>
        </:actions>
      </.header>

      <.table
        id="envelopes"
        rows={@streams.envelopes}
        row_click={fn {_id, envelope} -> JS.navigate(~p"/envelopes/#{envelope}") end}
      >
        <:col :let={{_id, envelope}} label="Name">{envelope.name}</:col>
        <:col :let={{_id, envelope}} label="Balance">{envelope.balance}</:col>
        <:action :let={{_id, envelope}}>
          <div class="sr-only">
            <.link navigate={~p"/envelopes/#{envelope}"}>Show</.link>
          </div>
          <.link navigate={~p"/envelopes/#{envelope}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, envelope}}>
          <.link
            phx-click={JS.push("delete", value: %{id: envelope.id}) |> hide("##{id}")}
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
      Finance.subscribe_envelopes(socket.assigns.current_scope)
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Envelopes")
     |> stream(:envelopes, list_envelopes(socket.assigns.current_scope))}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    envelope = Finance.get_envelope!(socket.assigns.current_scope, id)
    {:ok, _} = Finance.delete_envelope(socket.assigns.current_scope, envelope)

    {:noreply, stream_delete(socket, :envelopes, envelope)}
  end

  @impl true
  def handle_info({type, %Enveloper.Finance.Envelope{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply,
     stream(socket, :envelopes, list_envelopes(socket.assigns.current_scope), reset: true)}
  end

  defp list_envelopes(current_scope) do
    Finance.list_envelopes_with_balance(current_scope)
  end
end
