defmodule AresWeb.AppLive.CompanyDetail do
  use AresWeb, :app_view

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    case Ares.Companies.get_company(id) do
      nil ->
        {:ok,
         socket
         |> put_flash(:error, "Empresa não encontrada.")
         |> push_navigate(to: ~p"/app/empresas")}

      company ->
        {:ok,
         socket
         |> assign(:current_path, "/app/empresas/#{company.id}")
         |> assign(:company, company)}
    end
  end
end
