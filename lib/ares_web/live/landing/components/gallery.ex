defmodule AresWeb.Components.Gallery do
  @moduledoc """
  A full-width strip of photos that loops sideways on its own (`animate-marquee`
  in app.css) and pauses on hover. Render it outside padded sections so it
  runs edge to edge.

  The strip is drawn twice, in sync: photos in ASCII (like the hero), and
  over them the real photos, visible only through a lens in the middle of
  the screen (`clip-lens`). Each photo develops as it passes the centre, on
  touch screens too. Pure CSS: no hook.
  """
  use Phoenix.Component

  alias AresWeb.Components.Ascii

  @art_dir Path.join(__DIR__, "gallery")
  @art (for file <- File.ls!(@art_dir), Path.extname(file) == ".txt", into: %{} do
          path = Path.join(@art_dir, file)
          @external_resource path
          {Path.rootname(file), Ascii.read!(path)}
        end)

  attr :id, :string, default: "landing-gallery"
  attr :images, :list, required: true
  attr :class, :any, default: nil

  def gallery(assigns) do
    assigns = assign(assigns, :art, @art)

    ~H"""
    <div class={@class}>
      <div
        id={@id}
        class="group relative overflow-x-auto motion-safe:overflow-hidden motion-safe:mask-x-from-92% hover:[&_.marquee-track]:[animation-play-state:paused]"
      >
        <.strip :let={src} images={@images} class="motion-reduce:hidden">
          <% art = @art[Path.basename(src, Path.extname(src))] %>
          <div :if={art} class={[Ascii.scene_class(), "size-full"]} style={Ascii.scene_style(art)}>
            <pre class="text-subtle">{art}</pre>
          </div>
          <img
            :if={!art}
            src={src}
            alt=""
            loading="eager"
            decoding="async"
            class="size-full object-cover"
          />
        </.strip>

        <div class="pointer-events-none absolute inset-0 motion-safe:clip-lens motion-reduce:static">
          <.strip :let={src} images={@images}>
            <img
              src={src}
              alt=""
              loading="eager"
              decoding="async"
              class="size-full object-cover motion-safe:transition-transform motion-safe:duration-450 motion-safe:ease-lens motion-safe:group-hover:scale-107 motion-safe:group-hover:duration-3000 motion-safe:group-hover:ease-lens-slow"
            />
          </.strip>
        </div>
      </div>

      <div class="mt-4 page-px flex justify-end">
        <.link
          navigate="/gallery"
          class="font-jersey10 uppercase text-xl leading-none text-foreground underline decoration-secondary decoration-2 underline-offset-4 transition-colors hover:text-secondary"
        >
          All photos
        </.link>
      </div>
    </div>
    """
  end

  attr :images, :list, required: true
  attr :class, :any, default: nil
  slot :inner_block, required: true

  defp strip(assigns) do
    ~H"""
    <ul class={["marquee-track flex w-max motion-safe:animate-marquee", @class]} aria-hidden="true">
      <li :for={src <- @images ++ @images} class="shrink-0 pr-4">
        <div class="h-56 sm:h-80 aspect-3/2 bg-background overflow-hidden">
          {render_slot(@inner_block, src)}
        </div>
      </li>
    </ul>
    """
  end
end
