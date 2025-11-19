defmodule EnveloperWeb.EnvelopeLive.Form do
  use EnveloperWeb, :live_view

  alias Enveloper.Finance
  alias Enveloper.Finance.Envelope

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage envelope records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="envelope-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} type="text" label="Name" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Envelope</.button>
          <.button navigate={return_path(@current_scope, @return_to, @envelope)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    envelope = Finance.get_envelope!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Envelope")
    |> assign(:envelope, envelope)
    |> assign(:form, to_form(Finance.change_envelope(socket.assigns.current_scope, envelope)))
  end

  defp apply_action(socket, :new, _params) do
    envelope = %Envelope{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Envelope")
    |> assign(:envelope, envelope)
    |> assign(:form, to_form(Finance.change_envelope(socket.assigns.current_scope, envelope)))
  end

  @impl true
  def handle_event("validate", %{"envelope" => envelope_params}, socket) do
    changeset =
      Finance.change_envelope(
        socket.assigns.current_scope,
        socket.assigns.envelope,
        envelope_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"envelope" => envelope_params}, socket) do
    save_envelope(socket, socket.assigns.live_action, envelope_params)
  end

  defp save_envelope(socket, :edit, envelope_params) do
    case Finance.update_envelope(
           socket.assigns.current_scope,
           socket.assigns.envelope,
           envelope_params
         ) do
      {:ok, envelope} ->
        {:noreply,
         socket
         |> put_flash(:info, "Envelope updated successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, envelope)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_envelope(socket, :new, envelope_params) do
    case Finance.create_envelope(socket.assigns.current_scope, envelope_params) do
      {:ok, envelope} ->
        {:noreply,
         socket
         |> put_flash(:info, "Envelope created successfully")
         |> push_navigate(
           to: return_path(socket.assigns.current_scope, socket.assigns.return_to, envelope)
         )}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path(_scope, "index", _envelope), do: ~p"/envelopes"
  defp return_path(_scope, "show", envelope), do: ~p"/envelopes/#{envelope}"
end
