defmodule AresWeb.Components.QrCode do
  @moduledoc """
  Reusable components for rendering participant QR codes and camera QR scanners.
  """
  use Phoenix.Component
  use Gettext, backend: AresWeb.Gettext

  alias Ares.QrCodes

  @doc """
  Renders the participant's personal QR Code on a high-contrast white card.
  """
  attr :user, :map, required: true
  attr :class, :string, default: ""

  def participant_qr(assigns) do
    svg =
      assigns.user
      |> QrCodes.encode_participant_token()
      |> QrCodes.to_svg(width: 220)

    assigns = assign(assigns, :svg, svg)

    ~H"""
    <div class={["flex flex-col items-center gap-3", @class]}>
      <div class="bg-white p-4 rounded-xl inline-block shadow-md border border-line">
        {Phoenix.HTML.raw(@svg)}
      </div>
      
      <div class="text-center font-inter">
        <p class="font-semibold text-foreground">{@user.name}</p>
        
        <p :if={Map.get(@user, :team)} class="text-sm text-muted">
          {gettext("Equipa:")} {@user.team.name}
        </p>
      </div>
    </div>
    """
  end

  @doc """
  Renders a camera-based QR scanner backed by the QrScanner LiveView hook,
  plus a manual code fallback form.
  """
  attr :id, :string, required: true
  attr :event, :string, default: "qr_scanned"
  attr :target, :any, default: nil
  attr :label, :string, default: nil
  attr :manual_placeholder, :string, default: nil

  def qr_scanner(assigns) do
    ~H"""
    <div class="space-y-4">
      <div
        id={@id}
        phx-hook="QrScanner"
        phx-update="ignore"
        data-event={@event}
        data-target={if @target, do: "##{@id}"}
        class="bg-surface border border-line rounded-xl p-4 space-y-4"
      >
        <div class="flex items-center justify-between gap-2">
          <p class="font-jersey10 text-2xl text-foreground">{@label || gettext("Ler QR Code")}</p>
        </div>
        
        <div
          data-qr-reader
          class="w-full max-w-sm mx-auto overflow-hidden rounded-lg bg-black/80 min-h-[260px] flex items-center justify-center text-center px-4 text-sm text-white"
        >
          {gettext("Prima \"Abrir Câmara\" para iniciar a leitura.")}
        </div>
        
        <p
          data-qr-error
          class="hidden text-sm text-red-800 bg-red-50 border border-red-300 rounded-lg p-3"
        >
        </p>
        
        <div class="flex flex-wrap gap-3 justify-center">
          <button
            type="button"
            data-qr-start
            class="px-5 py-3 rounded-lg bg-primary text-background font-semibold cursor-pointer hover:opacity-90 transition-opacity"
          >
            {gettext("Abrir Câmara")}
          </button>
          <button
            type="button"
            data-qr-stop
            class="hidden px-5 py-3 rounded-lg bg-surface-hover text-foreground border border-line font-semibold cursor-pointer"
          >
            {gettext("Parar Câmara")}
          </button>
        </div>
      </div>
      
      <form phx-submit={@event} phx-target={@target} class="flex flex-col sm:flex-row gap-2">
        <input
          type="text"
          name="code"
          placeholder={@manual_placeholder || gettext("Colar ou escrever código manualmente...")}
          class="flex-1 px-3 py-2 rounded-lg bg-surface border border-line text-foreground text-sm"
        />
        <button
          type="submit"
          class="px-4 py-2 rounded-lg bg-surface border border-line text-foreground text-sm font-semibold cursor-pointer hover:bg-surface-hover"
        >
          {gettext("Validar código")}
        </button>
      </form>
    </div>
    """
  end
end
