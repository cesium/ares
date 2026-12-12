defmodule AresWeb.AppLive.Team do
  use AresWeb, :app_view

  import AresWeb.Components.QrCode

  @impl true
  def mount(_params, _session, socket) do
    user = socket.assigns.current_scope.user

    user =
      case Map.get(user, :team) do
        %Ecto.Association.NotLoaded{} -> Ares.Repo.preload(user, team: :members)
        _ -> user
      end

    # Dados de teste até ligar às tabelas do Supabase na Etapa #3
    saldo_olimpicos = 130
    desafio = "Desafio #2 — Mobilidade Sustentável no Campus"

    movimentos = [
      %{
        id: 1,
        tipo: :entrada,
        valor: 50,
        descricao: "Visita à banca — Empresa Exemplo",
        data: "Hoje, 14:30"
      },
      %{
        id: 2,
        tipo: :saida,
        valor: 20,
        descricao: "Banca de Materiais — Kit Arduíno + Jumpers",
        data: "Hoje, 13:15"
      },
      %{
        id: 3,
        tipo: :entrada,
        valor: 100,
        descricao: "Orçamento inicial da equipa",
        data: "Hoje, 10:00"
      }
    ]

    {:ok,
     assign(socket,
       user: user,
       current_path: "/app/equipa",
       saldo_olimpicos: saldo_olimpicos,
       desafio: desafio,
       movimentos: movimentos
     )}
  end
end
