defmodule Ares.Schedule do
  @moduledoc """
  The Schedule context: activities of the Olimpíadas da Engenharia and of the Job Fair.
  """

  import Ecto.Query, warn: false
  alias Ares.Repo

  alias Ares.Schedule.Event

  @doc """
  Returns all events, ordered by start time.
  """
  def list_events do
    Event
    |> order_by([e], asc: e.starts_at)
    |> Repo.all()
  end

  @doc """
  Gets a single event. Raises `Ecto.NoResultsError` if it does not exist.
  """
  def get_event!(id), do: Repo.get!(Event, id)

  @doc """
  Creates an event.
  """
  def create_event(attrs) do
    %Event{}
    |> Event.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an event (e.g. when an activity is delayed).
  """
  def update_event(%Event{} = event, attrs) do
    event
    |> Event.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an event.
  """
  def delete_event(%Event{} = event), do: Repo.delete(event)

  @doc """
  Returns a changeset for tracking event changes.
  """
  def change_event(%Event{} = event, attrs \\ %{}), do: Event.changeset(event, attrs)
end
