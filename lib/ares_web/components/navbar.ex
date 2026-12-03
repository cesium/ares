defmodule AresWeb.Components.Navbar do
  @moduledoc """
  Navigation component with mobile and desktop layouts.
  """
  use Phoenix.Component

  import AresWeb.CoreComponents

  alias Ares.Accounts.User
  alias Ares.Event
  alias Phoenix.LiveView.JS

  @doc """
  Renders the navigation dock (top on desktop, bottom on mobile, within
  thumb reach) and the mobile menu, which slides up from the bottom.
  """
  attr :user, :map, default: nil

  def navbar(assigns) do
    ~H"""
    <header
      id="page-header"
      phx-hook="HeaderScroll"
      class="z-60 fixed bottom-4 lg:bottom-auto lg:top-4 left-1/2 -translate-x-1/2 w-36 lg:w-max flex h-14 items-center justify-evenly lg:justify-start lg:gap-4 pixel-corners bg-secondary text-secondary-content lg:bg-surface lg:text-foreground lg:px-2 font-jersey10 text-xl"
    >
      <.link
        navigate="/"
        class="flex size-10 shrink-0 items-center justify-center"
        aria-label="BugsByte home"
      >
        <img src="/images/brand/gub-logo-white.png" alt="" class="h-7 w-auto max-lg:invert" />
      </.link>

      <nav class="hidden lg:block">
        <ul class="flex items-center whitespace-nowrap">
          <li :for={{label, attrs} <- nav_links(@user)}>
            <.nav_link class="h-10 px-3" {attrs}>{label}</.nav_link>
          </li>
        </ul>
      </nav>

      <div class="relative hidden lg:block">
        <%= if @user do %>
          <button
            popovertarget="profile-menu"
            onclick="const r = this.getBoundingClientRect(), m = document.getElementById('profile-menu');
              m.style.top = r.bottom + 20 + 'px';
              m.style.right = document.documentElement.clientWidth - r.right + 'px';"
            class="size-10 cursor-pointer pixel-corners bg-foreground text-background hover:bg-muted transition-colors"
            aria-label={"Account menu for #{@user.name}"}
          >
            {String.first(@user.name)}
          </button>
          <div
            id="profile-menu"
            popover
            class="inset-auto m-0 w-48 py-2 pixel-corners bg-surface text-foreground font-jersey10 text-lg"
          >
            <p class="truncate px-4 pt-1 pb-2 mb-1 border-b border-line">{@user.name}</p>
            <.link
              :if={@user.type == :attendee}
              navigate="/app"
              class="block px-4 py-1 text-muted hover:text-foreground"
            >
              App
            </.link>
            <.link
              :if={@user.type == :attendee}
              navigate="/app/profile"
              class="block px-4 py-1 text-muted hover:text-foreground"
            >
              View profile
            </.link>
            <.link
              :if={User.admin?(@user)}
              navigate="/backoffice/attendees"
              class="block px-4 py-1 text-muted hover:text-foreground"
            >
              Backoffice
            </.link>
            <.link navigate="/users/settings" class="block px-4 py-1 text-muted hover:text-foreground">
              Settings
            </.link>
            <.link
              href="/users/log-out"
              method="delete"
              class="block px-4 py-1 text-muted hover:text-foreground"
            >
              Log out
            </.link>
          </div>
        <% else %>
          <.account_button />
        <% end %>
      </div>

      <button
        id="open-nav-button"
        type="button"
        class="lg:hidden flex size-10 items-center justify-center text-secondary-content"
        aria-label="Open navigation"
        phx-click={show_mobile_menu()}
      >
        <.icon name="hero-bars-3" class="size-6" />
      </button>
    </header>

    <div
      id="mobile-menu-container"
      class="fixed inset-0 z-100 lg:hidden"
      aria-modal="true"
      style="display: none;"
    >
      <div
        id="mobile-menu"
        class="flex h-dvh w-full flex-col justify-end gap-10 bg-background p-4 text-foreground font-jersey10"
      >
        <nav class="px-2">
          <ul class="flex flex-col gap-1 text-4xl">
            <li :for={{label, attrs} <- nav_links(@user)}>
              <.nav_link class="py-1" {attrs}>{label}</.nav_link>
            </li>
            <li :if={User.admin?(@user)}>
              <.nav_link class="py-1" navigate="/backoffice/attendees">Backoffice</.nav_link>
            </li>
          </ul>
        </nav>

        <div class="flex flex-col gap-4 px-2 text-xl">
          <%= if @user do %>
            <.button
              :if={@user.type == :attendee}
              navigate="/app"
              variant="light"
              text="Open app"
              class="w-full"
            />
            <div class="flex gap-6 text-muted">
              <.link
                :if={@user.type == :attendee}
                navigate="/app/profile"
                class="hover:text-foreground"
              >
                Profile
              </.link>
              <.link navigate="/users/settings" class="hover:text-foreground">Settings</.link>
              <.link href="/users/log-out" method="delete" class="hover:text-foreground">
                Log out
              </.link>
            </div>
          <% else %>
            <.account_button class="w-full" />
          <% end %>
        </div>

        <div class="flex h-14 w-36 shrink-0 items-center justify-evenly self-center pixel-corners bg-secondary text-secondary-content">
          <.link
            navigate="/"
            class="flex size-10 items-center justify-center"
            aria-label="BugsByte home"
          >
            <img src="/images/brand/gub-logo-white.png" alt="" class="h-7 w-auto invert" />
          </.link>
          <button
            id="close-nav-button"
            type="button"
            class="flex size-10 items-center justify-center text-secondary-content"
            aria-label="Close navigation"
            phx-click={hide_mobile_menu()}
          >
            <.icon name="hero-x-mark" class="size-6" />
          </button>
        </div>
      </div>
    </div>
    """
  end

  defp nav_links(user) do
    [
      {"FAQs", [navigate: "/faqs"]},
      {"Gallery", [navigate: "/gallery"]},
      {"Schedule", [navigate: "/schedule"]},
      user && user.type == :attendee && {"Teams", [navigate: "/app/team"]},
      {"Regulation", [href: "/docs/regulation.pdf", target: "_blank"]},
      {"Previous edition", [href: "https://2025.bugsbyte.org/"]}
    ]
    |> Enum.filter(& &1)
  end

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate target)
  slot :inner_block, required: true

  defp nav_link(assigns) do
    ~H"""
    <.link
      class={[
        "flex items-center gap-2 text-muted hover:text-foreground current:text-foreground transition-colors",
        "before:hidden before:size-1.5 before:bg-secondary current:before:block",
        @class
      ]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  attr :class, :any, default: nil

  defp account_button(assigns) do
    ~H"""
    <.button
      :if={!Event.registrations_open?()}
      href="/log-in"
      variant="light"
      text="Log in"
      class={["btn-sm", @class]}
    />
    <.button
      :if={Event.registrations_open?()}
      href="/register"
      variant="light"
      text="Register"
      class={["btn-sm", @class]}
    />
    """
  end

  defp show_mobile_menu(js \\ %JS{}) do
    js
    |> JS.add_class("overflow-hidden", to: "body")
    |> JS.show(
      to: "#mobile-menu-container",
      display: "flex",
      transition: {"transition fade-in duration-200", "opacity-0", "opacity-100"}
    )
    |> JS.show(
      to: "#mobile-menu",
      display: "flex",
      time: 300,
      transition:
        {"transition ease-out duration-300 transform", "translate-y-full", "translate-y-0"}
    )
  end

  defp hide_mobile_menu(js \\ %JS{}) do
    js
    |> JS.remove_class("overflow-hidden", to: "body")
    |> JS.hide(
      to: "#mobile-menu-container",
      transition: {"transition fade-out duration-200", "opacity-100", "opacity-0"}
    )
    |> JS.hide(
      to: "#mobile-menu",
      time: 300,
      transition:
        {"transition ease-in duration-300 transform", "translate-y-0", "translate-y-full"}
    )
  end
end
