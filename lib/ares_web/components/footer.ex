defmodule AresWeb.Components.Footer do
  @moduledoc """
  Site footer. Closes the page with the BugsByte beetle in ASCII, the
  permanent bug, answering this edition's bee in the hero; beside it the
  event facts, the site links and how to reach us.
  """
  use Phoenix.Component

  alias AresWeb.Components.Ascii

  @beetle_path Path.join([__DIR__, "footer", "beetle.txt"])
  @external_resource @beetle_path
  @beetle Ascii.read!(@beetle_path)
  @beetle_style Ascii.scene_style(@beetle)

  def footer(assigns) do
    assigns = assign(assigns, beetle: @beetle, beetle_style: @beetle_style)

    ~H"""
    <footer class="bg-background page-px pt-16 pb-24 lg:pb-8 border-t border-line font-jersey10">
      <div class="flex flex-col gap-12 lg:flex-row lg:items-center lg:justify-between">
        <.link
          navigate="/"
          class="block shrink-0 w-28 sm:w-36 lg:w-40"
          aria-label="BugsByte home"
        >
          <div
            class={[Ascii.scene_class(), "aspect-(--ascii-aspect)"]}
            style={@beetle_style}
            aria-hidden="true"
          >
            <pre class="text-muted">{@beetle}</pre>
          </div>
        </.link>

        <div class="lg:w-3/5 grid grid-cols-2 sm:grid-cols-3 gap-10 text-xl leading-tight">
          <section>
            <h2 class="text-2xl text-foreground mb-4">Event</h2>
            <ul class="space-y-2 text-muted">
              <li class="text-secondary">19–21 March 2027</li>
              <li>University of Minho Sports Complex</li>
              <li>Braga</li>
            </ul>
          </section>

          <nav aria-label="Footer">
            <h2 class="text-2xl text-foreground mb-4">Explore</h2>
            <ul class="space-y-2">
              <li :for={{label, attrs} <- links()}>
                <.link class="text-muted hover:text-foreground transition-colors" {attrs}>
                  {label}
                </.link>
              </li>
            </ul>
          </nav>

          <section>
            <h2 class="text-2xl text-foreground mb-4">Contact</h2>
            <ul class="space-y-2">
              <li>
                <a
                  href="mailto:geral@bugsbyte.org"
                  class="text-muted hover:text-foreground transition-colors"
                >
                  geral@bugsbyte.org
                </a>
              </li>
              <li>
                <a
                  href="https://www.instagram.com/bugs.byte/"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="text-muted hover:text-foreground transition-colors"
                >
                  Instagram
                </a>
              </li>
            </ul>
          </section>
        </div>
      </div>

      <div class="mt-16 pt-6 border-t border-line flex flex-col gap-2 sm:flex-row sm:justify-between font-inter text-sm text-muted">
        <span>© 2027 BugsByte</span>
        <span>
          Organised by
          <a
            href="https://cesium.di.uminho.pt"
            target="_blank"
            rel="noopener noreferrer"
            class="link-inline"
          >
            CeSIUM
          </a>
        </span>
      </div>
    </footer>
    """
  end

  defp links do
    [
      {"FAQs", [navigate: "/faqs"]},
      {"Gallery", [navigate: "/gallery"]},
      {"Regulation", [href: "/docs/regulation.pdf", target: "_blank"]},
      {"Previous edition", [href: "https://2025.bugsbyte.org/"]}
    ]
  end
end
