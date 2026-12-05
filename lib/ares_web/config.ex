defmodule AresWeb.Config do
  @moduledoc """
  Sidebar pages for each section. A page highlights its entry by assigning
  `:current_page` to the entry's `key`.
  """

  def app_pages do
    [
      %{key: :home, title: "Home", icon: "hero-home", url: "/app"},
      %{key: :schedule, title: "Schedule", icon: "hero-calendar-days", url: "/app/schedule"},
      %{key: :team, title: "Team", icon: "hero-users", url: "/app/team"},
      %{key: :profile, title: "Profile", icon: "hero-user", url: "/app/profile"}
    ]
  end

  def backoffice_pages do
    [
      %{
        key: :attendees,
        title: "Attendees",
        icon: "hero-user-group",
        url: "/backoffice/attendees"
      },
      %{key: :teams, title: "Teams", icon: "hero-users", url: "/backoffice/teams"},
      %{key: :payments, title: "Payments", icon: "hero-credit-card", url: "/backoffice/payments"},
      %{
        key: :event_settings,
        title: "Event Settings",
        icon: "hero-cog-6-tooth",
        url: "/backoffice/event_settings"
      },
      %{
        key: :companies,
        title: "Companies",
        icon: "hero-building-office",
        url: "/backoffice/companies"
      },
      %{
        key: :schedule,
        title: "Schedule",
        icon: "hero-calendar-days",
        url: "/backoffice/schedule"
      }
    ]
  end
end
