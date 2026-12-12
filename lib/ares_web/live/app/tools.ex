defmodule AresWeb.AppLive.Tools do
  use AresWeb, :app_view

  @impl true
  def mount(_params, _session, socket) do
    # Dados de teste até ligar às tabelas tools e tool_loans na Etapa #3
    ferramentas = [
      %{
        id: 1,
        nome: "Multímetro Digital",
        categoria: "Medição",
        estado: :disponivel,
        instrucoes:
          "1. Seleciona a grandeza e a escala adequadas antes de encostar as pontas de prova.\n2. Nunca meças resistência ou continuidade com o circuito ligado à corrente.\n3. Desliga o seletor no final da utilização."
      },
      %{
        id: 2,
        nome: "Estação de Soldadura + Estanho",
        categoria: "Eletrónica",
        estado: :em_uso,
        instrucoes:
          "1. Usa óculos de proteção e trabalha numa zona ventilada.\n2. Pousa sempre o ferro no suporte metálico quando não estiveres a soldar.\n3. Não toques na ponta (atinge 350°C) e desliga a estação antes de devolver."
      },
      %{
        id: 3,
        nome: "Pistola de Cola Quente",
        categoria: "Montagem",
        estado: :disponivel,
        instrucoes:
          "1. Apoia a pistola no suporte próprio enquanto aquece.\n2. Evita o contacto direto da cola fundida com a pele.\n3. Desliga da tomada assim que terminares."
      },
      %{
        id: 4,
        nome: "Paquímetro Digital",
        categoria: "Medição",
        estado: :disponivel,
        instrucoes:
          "1. Limpa as faces de medição antes de ligar.\n2. Prime ZERO com as maxilas fechadas para calibrar.\n3. Guarda na caixa protetora após o uso."
      }
    ]

    {:ok,
     assign(socket,
       current_path: "/app/ferramentas",
       ferramentas: ferramentas,
       selected_tool: nil
     )}
  end

  @impl true
  def handle_event("open_instructions", %{"id" => id}, socket) do
    tool_id = String.to_integer(id)
    tool = Enum.find(socket.assigns.ferramentas, &(&1.id == tool_id))
    {:noreply, assign(socket, selected_tool: tool)}
  end

  @impl true
  def handle_event("close_instructions", _params, socket) do
    {:noreply, assign(socket, selected_tool: nil)}
  end
end
