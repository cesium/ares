defmodule AresWeb.Components.Page do
  @moduledoc """
  Standard page chrome: canonical width and padding, a title, an optional
  subtitle and the page content.
  """
  use Phoenix.Component

  attr :title, :string, required: true

  attr :width, :string,
    default: "reading",
    values: ~w(narrow reading wide),
    doc:
      "narrow: a form column (log in); reading: the default; wide: content may use the full layout width while the title stays in the reading column (gallery)"

  slot :subtitle
  slot :inner_block, required: true

  def page(assigns) do
    ~H"""
    <div class={[
      "mx-auto pt-8 pb-8 sm:pb-12 md:pb-16",
      case @width do
        "narrow" -> "px-12 sm:px-0 max-w-xl"
        "reading" -> "page-px max-w-5xl"
        "wide" -> "page-px page-wide"
      end
    ]}>
      <div class={["mb-8 sm:mb-12 md:mb-16", @width == "wide" && "page-column"]}>
        <h1 class="text-foreground text-5xl md:text-6xl lg:text-7xl font-jersey10 mb-6 sm:mb-8 mt-2 lg:mt-16">
          {@title}
        </h1>
        <div :if={@subtitle != []} class="mb-6 sm:mb-8">
          <p class="text-foreground text-xl lg:text-2xl xl:text-3xl font-jersey10 uppercase">
            {render_slot(@subtitle)}
          </p>
        </div>
      </div>

      {render_slot(@inner_block)}
    </div>
    """
  end
end
