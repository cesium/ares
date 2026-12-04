defmodule AresWeb.OnboardingLive.PaymentStatus do
  use AresWeb, :onboarding_view

  alias Ares.Billing

  @impl true
  def mount(%{"id" => order_id}, _session, %{assigns: %{current_scope: %{user: user}}} = socket) do
    case Billing.get_payment_by_order_id(order_id) do
      %{team_id: team_id} = payment when not is_nil(team_id) and team_id == user.team_id ->
        {:ok, on_status(socket, payment)}

      _ ->
        {:ok,
         socket
         |> put_flash(:error, "Payment not found.")
         |> redirect(to: ~p"/app/team")}
    end
  end

  @impl true
  def handle_info({:payment_order_updated, payment}, socket) do
    {:noreply, on_status(socket, payment)}
  end

  defp on_status(socket, %{status: :completed}) do
    socket
    |> put_flash(:info, "Payment confirmed. See you at the event!")
    |> push_navigate(to: ~p"/app")
  end

  defp on_status(socket, %{status: :canceled}) do
    socket
    |> put_flash(:error, "The payment was canceled. You can try again from your team page.")
    |> push_navigate(to: ~p"/app/team")
  end

  defp on_status(socket, payment) do
    if connected?(socket), do: Billing.subscribe_to_payment_order_updates(payment.order_id)
    assign(socket, payment: payment)
  end
end
