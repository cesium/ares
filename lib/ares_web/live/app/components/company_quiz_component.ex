defmodule AresWeb.CompanyQuizComponent do
  @moduledoc """
  Reusable LiveComponent for scanning a company booth QR code, answering a
  multiple-choice quiz question, and confirming the visit.
  """
  use AresWeb, :live_component

  import AresWeb.Components.QrCode

  alias Ares.QrCodes

  @default_reward_olimpicos 15

  @doc """
  Returns the expected QR secret for a company (mock fallback until DB field exists).
  """
  def expected_qr_secret(company) do
    Map.get(company, :qr_secret) || "company-#{company.id}"
  end

  @doc """
  Validates whether a scanned QR code payload matches the given company.
  """
  def validate_company_qr(code, company) do
    expected_secret = expected_qr_secret(company)
    company_id = to_string(company.id)

    # credo:disable-for-next-line
    # TODO(DB): validar exclusivamente contra company.qr_secret quando o campo existir na BD
    case QrCodes.decode_qr(code) do
      {:ok, {:company, %{qr_secret: secret}}} when secret in [expected_secret, company_id] ->
        :ok

      {:ok, {:company, _other}} ->
        {:error, :wrong_company}

      {:ok, {:raw, raw}} when raw == expected_secret ->
        :ok

      {:ok, _other} ->
        {:error, :not_company}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Returns true when the user exists and does not yet have a CV uploaded.
  """
  def missing_cv?(nil), do: false

  def missing_cv?(user) do
    Map.get(user, :cv) in [nil, ""]
  end

  @doc """
  Registers a confirmed company visit for the user and awards Olímpicos when applicable.
  """
  def register_company_visit(user, company) do
    reward = Map.get(company, :reward_olimpicos) || @default_reward_olimpicos
    has_team = not is_nil(user) and not is_nil(Map.get(user, :team_id))

    # credo:disable-for-next-line
    # TODO(DB): 1) Inserir o registo em `cv_shares` (evitando duplicados).
    # credo:disable-for-next-line
    # TODO(DB): 2) Se user.team_id != nil, creditar company.reward_olimpicos no saldo da equipa.
    {:ok,
     %{
       company_id: company.id,
       user_id: user && user.id,
       has_team: has_team,
       awarded_olimpicos: if(has_team, do: reward, else: 0)
     }}
  end

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(:id, assigns.id)
     |> assign(:company, assigns.company)
     |> assign(:current_user, assigns[:current_user])
     |> assign_new(:step, fn -> :scan end)
     |> assign_new(:error_message, fn -> nil end)
     |> assign_new(:selected_option, fn -> nil end)
     |> assign_new(:confirmation_result, fn -> nil end)}
  end

  @impl true
  def handle_event("qr_scanned", %{"code" => code}, socket) do
    case validate_company_qr(code, socket.assigns.company) do
      :ok ->
        {:noreply,
         socket
         |> assign(:step, :quiz)
         |> assign(:error_message, nil)
         |> assign(:selected_option, nil)}

      {:error, reason} ->
        {:noreply,
         socket
         |> assign(:error_message, format_qr_error(reason))
         |> push_event("qr_scanner_reset", %{})}
    end
  end

  def handle_event("submit_answer", params, socket) do
    option = get_in(params, ["quiz", "option"])
    quiz = mock_quiz(socket.assigns.company)

    cond do
      option in [nil, ""] ->
        {:noreply,
         assign(socket, :error_message, gettext("Seleciona uma opção antes de submeter."))}

      option != quiz.correct_option_id ->
        {:noreply,
         socket
         |> assign(:selected_option, option)
         |> assign(:error_message, gettext("Resposta incorreta. Tenta novamente!"))}

      true ->
        {:ok, result} =
          register_company_visit(socket.assigns.current_user, socket.assigns.company)

        {:noreply,
         socket
         |> assign(:step, :confirmed)
         |> assign(:confirmation_result, result)
         |> assign(:error_message, nil)}
    end
  end

  def handle_event("close_quiz", _params, socket) do
    {:noreply,
     socket
     |> assign(:step, :scan)
     |> assign(:error_message, nil)
     |> assign(:selected_option, nil)
     |> push_event("qr_scanner_reset", %{})}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :quiz, mock_quiz(assigns.company))

    ~H"""
    <section id={@id} class="mt-6 bg-surface border border-line rounded-xl p-5 space-y-4">
      <div>
        <h2 class="text-2xl font-jersey10 text-foreground">
          {gettext("Confirmar Visita à Empresa")}
        </h2>
        
        <p class="text-sm text-muted mt-1">
          {gettext(
            "Lê o QR Code na banca da empresa e responde corretamente à pergunta para validar a visita."
          )}
        </p>
      </div>
      
      <div
        :if={missing_cv?(@current_user)}
        class="rounded-lg border border-amber-300 bg-amber-50 p-3.5 text-sm text-amber-900 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2"
      >
        <span>
          {gettext(
            "Ainda não tens CV carregado. Carrega o teu CV no perfil para o partilhares com as empresas."
          )}
        </span>
        <.link
          navigate={~p"/app/profile"}
          class="font-semibold underline text-amber-900 hover:text-amber-700 shrink-0"
        >
          {gettext("Carregar CV no perfil")}
        </.link>
      </div>
      
      <%= if @step == :scan do %>
        <div
          :if={@error_message}
          class="rounded-lg border border-red-300 bg-red-50 p-3 text-sm text-red-800"
        >
          {@error_message}
        </div>
        
        <.qr_scanner
          id={"#{@id}-scanner"}
          event="qr_scanned"
          target={@myself}
          label={gettext("Ler QR Code da Empresa")}
          manual_placeholder={gettext("Colar código/JSON da empresa...")}
        />
      <% end %>
      
      <%= if @step == :quiz do %>
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby={"#{@id}-quiz-title"}
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4"
        >
          <div class="w-full max-w-lg rounded-2xl bg-surface border border-line p-6 shadow-2xl space-y-5">
            <div class="flex items-start justify-between gap-4">
              <div>
                <p class="text-xs font-semibold uppercase tracking-wider text-primary">
                  {@company.name}
                </p>
                
                <h3 id={"#{@id}-quiz-title"} class="text-2xl font-jersey10 text-foreground mt-0.5">
                  {gettext("Pergunta da Empresa")}
                </h3>
              </div>
              
              <button
                type="button"
                phx-click="close_quiz"
                phx-target={@myself}
                aria-label={gettext("Cancelar")}
                class="p-1 text-muted hover:text-foreground cursor-pointer"
              >
                <.icon name="hero-x-mark" class="w-6 h-6" />
              </button>
            </div>
            
            <p class="text-base text-foreground font-medium">{@quiz.question}</p>
            
            <div
              :if={@error_message}
              class="rounded-lg border border-red-300 bg-red-50 p-3 text-sm text-red-800"
            >
              {@error_message}
            </div>
            
            <form
              id={"#{@id}-quiz-form"}
              phx-submit="submit_answer"
              phx-target={@myself}
              class="space-y-3"
            >
              <%= for opt <- @quiz.options do %>
                <label class={[
                  "flex items-center gap-3 p-3 rounded-lg border cursor-pointer transition-colors",
                  if(@selected_option == opt.id,
                    do: "border-primary bg-primary/10",
                    else: "border-line bg-background hover:bg-surface-hover"
                  )
                ]}>
                  <input
                    type="radio"
                    name="quiz[option]"
                    value={opt.id}
                    checked={@selected_option == opt.id}
                    class="accent-primary"
                  /> <span class="text-sm text-foreground">{opt.label}</span>
                </label>
              <% end %>
              
              <div class="flex flex-wrap gap-3 pt-2">
                <button
                  type="submit"
                  class="flex-1 py-3 px-5 rounded-xl bg-primary text-background font-bold cursor-pointer hover:opacity-90"
                >
                  {gettext("Submeter resposta")}
                </button>
                <button
                  type="button"
                  phx-click="close_quiz"
                  phx-target={@myself}
                  class="py-3 px-5 rounded-xl bg-surface-hover border border-line text-foreground font-semibold cursor-pointer"
                >
                  {gettext("Cancelar")}
                </button>
              </div>
            </form>
          </div>
        </div>
      <% end %>
      
      <%= if @step == :confirmed do %>
        <div class="rounded-xl border border-green-300 bg-green-50 p-5 space-y-2">
          <div class="flex items-center gap-2 text-green-800 font-bold text-lg">
            <.icon name="hero-check-circle" class="w-6 h-6 shrink-0" />
            <span>{gettext("Visita confirmada")}</span>
          </div>
          
          <%= if @confirmation_result.has_team do %>
            <p class="text-sm text-green-900">
              {gettext(
                "O teu CV foi desbloqueado para %{company} e a tua equipa ganhou +%{amount} Olímpicos!",
                company: @company.name,
                amount: @confirmation_result.awarded_olimpicos
              )}
            </p>
          <% else %>
            <p class="text-sm text-green-900">
              {gettext(
                "O teu CV foi desbloqueado para %{company}. Como não pertences a nenhuma equipa, não foram creditados Olímpicos.",
                company: @company.name
              )}
            </p>
          <% end %>
        </div>
      <% end %>
    </section>
    """
  end

  defp mock_quiz(company) do
    %{
      question:
        gettext(
          "Qual é o principal objetivo da presença da %{company} no Dia do Emprego?",
          company: company.name
        ),
      options: [
        %{
          id: "a",
          label:
            gettext("Conhecer estudantes de engenharia e divulgar oportunidades de carreira.")
        },
        %{
          id: "b",
          label: gettext("Avaliar os projetos da competição como júri oficial.")
        },
        %{
          id: "c",
          label: gettext("Vender componentes eletrónicos diretamente às equipas.")
        },
        %{
          id: "d",
          label: gettext("Substituir a organização das Olimpíadas da Engenharia.")
        }
      ],
      correct_option_id: "a",
      reward_olimpicos: Map.get(company, :reward_olimpicos) || @default_reward_olimpicos
    }
  end

  defp format_qr_error(:empty), do: gettext("O código não pode estar vazio.")

  defp format_qr_error(:wrong_company),
    do: gettext("Este QR Code pertence a outra empresa.")

  defp format_qr_error(:not_company),
    do: gettext("Esse QR Code não pertence a uma empresa.")

  defp format_qr_error(_), do: gettext("Código QR inválido.")
end
