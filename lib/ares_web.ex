defmodule AresWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use AresWeb, :controller
      use AresWeb, :html

  The definitions below will be executed for every controller,
  component, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def static_paths, do: ~w(assets fonts images docs favicon.ico robots.txt)

  def router do
    quote do
      use Phoenix.Router, helpers: false

      # Import common connection and controller functions to use in pipelines
      import Plug.Conn
      import Phoenix.Controller
      import Phoenix.LiveView.Router
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  def controller do
    quote do
      use Phoenix.Controller, formats: [:html, :json]

      use Gettext, backend: AresWeb.Gettext

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  def live_view(opts \\ []) do
    quote do
      use Phoenix.LiveView, unquote(opts)

      import AresWeb.Components.Navbar

      unquote(html_helpers())
    end
  end

  def landing_view, do: live_view(layout: {AresWeb.Layouts, :landing})

  # Public pages that aren't the landing: auth and account settings.
  def site_view, do: live_view(layout: {AresWeb.Layouts, :site})

  # The pre-event funnel under /onboarding: form or join a team, then pay.
  def onboarding_view do
    quote do
      unquote(live_view(layout: {AresWeb.Layouts, :site}))

      on_mount {AresWeb.UserAuth, :require_attendee}

      import AresWeb.Components.Page
    end
  end

  # The attendee app under /app.
  def app_view do
    quote do
      unquote(live_view(layout: {AresWeb.Layouts, :app}))

      on_mount {AresWeb.UserAuth, :require_attendee}
    end
  end

  def backoffice_view do
    quote do
      unquote(live_view(layout: {AresWeb.Layouts, :backoffice}))

      on_mount {AresWeb.UserAuth, :require_admin}

      import AresWeb.Components.{BackofficeInfo, PaymentBadge}
    end
  end

  def view do
    quote do
      use Phoenix.View,
        root: "lib/ares_web/templates",
        namespace: AresWeb

      # Import convenience functions from controllers
      import Phoenix.Controller,
        only: [view_module: 1, view_template: 1]

      # Include shared imports and aliases for views
      unquote(html_helpers())
    end
  end

  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(html_helpers())
    end
  end

  def html do
    quote do
      use Phoenix.Component

      # Import convenience functions from controllers
      import Phoenix.Controller,
        only: [get_csrf_token: 0, view_module: 1, view_template: 1]

      # Include general helpers for rendering HTML
      unquote(html_helpers())
    end
  end

  defp html_helpers do
    quote do
      # Translation
      use Gettext, backend: AresWeb.Gettext

      # HTML escaping functionality
      import Phoenix.HTML
      # Core UI components
      import AresWeb.CoreComponents
      # Utils
      import AresWeb.Helpers

      # Common modules used in templates
      alias AresWeb.Layouts
      alias Phoenix.LiveView.JS

      # Routes generation with the ~p sigil
      unquote(verified_routes())
    end
  end

  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: AresWeb.Endpoint,
        router: AresWeb.Router,
        statics: AresWeb.static_paths()
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/live_view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
