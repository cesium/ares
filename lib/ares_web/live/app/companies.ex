defmodule AresWeb.AppLive.Companies do
  use AresWeb, :app_view

  @impl true
  def mount(_params, _session, socket) do
    companies = Ares.Companies.list_companies()

    {:ok,
     socket
     |> assign(:current_path, "/app/empresas")
     |> assign(:companies, companies)
     |> assign(:total, length(companies))
     # Etapa #3: este valor passa a vir da tabela company_visits (QR Code lido).
     |> assign(:visited, 0)}
  end

  defp progress_percent(_visited, 0), do: 0
  defp progress_percent(visited, total), do: round(visited / total * 100)
end
