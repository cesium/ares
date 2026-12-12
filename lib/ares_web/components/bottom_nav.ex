defmodule AresWeb.Components.BottomNav do
  @moduledoc """
  Bottom navigation bar component for mobile views.
  """
  use Phoenix.Component
  import AresWeb.CoreComponents

  attr :current_path, :string, default: "/app"

  def bottom_nav(assigns) do
    ~H"""
    <nav class="fixed bottom-0 left-0 right-0 z-50 border-t border-line bg-background/95 backdrop-blur md:hidden">
      <div class="mx-auto flex h-16 max-w-md items-center justify-around px-2">
        <.nav_item
          label="Equipa"
          icon="hero-user-group"
          path="/app"
          active={
            @current_path in [nil, "", "/app"] or
              String.starts_with?(@current_path || "", "/app/equipa")
          }
        />
        <.nav_item
          label="Cronograma"
          icon="hero-calendar-days"
          path="/app/cronograma"
          active={String.starts_with?(@current_path || "", "/app/cronograma")}
        />
        <.nav_item
          label="Empresas"
          icon="hero-building-office-2"
          path="/app/empresas"
          active={String.starts_with?(@current_path || "", "/app/empresas")}
        />
        <.nav_item
          label="Ferramentas"
          icon="hero-wrench-screwdriver"
          path="/app/ferramentas"
          active={String.starts_with?(@current_path || "", "/app/ferramentas")}
        />
      </div>
    </nav>
    """
  end

  attr :label, :string, required: true
  attr :icon, :string, required: true
  attr :path, :string, required: true
  attr :active, :boolean, default: false

  defp nav_item(assigns) do
    ~H"""
    <.link
      navigate={@path}
      class={[
        "flex flex-1 flex-col items-center justify-center gap-1 py-2 text-xs transition-colors",
        if(@active,
          do: "font-semibold text-primary",
          else: "font-medium opacity-60 hover:opacity-100"
        )
      ]}
    >
      <.icon name={@icon} class="h-6 w-6" />
      <span>{@label}</span>
    </.link>
    """
  end
end

