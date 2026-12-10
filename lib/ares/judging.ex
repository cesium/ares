defmodule Ares.Judging do
  @moduledoc """
  The Judging context.
  """

  import Ecto.Query, warn: false
  alias Ares.Repo

  alias Ares.Judging.Score

  @doc """
  Returns the list of scores.

  ## Examples

      iex> list_scores()
      [%Score{}, ...]

  """
  def list_scores do
    Repo.all(Score)
  end

  @doc """
  Gets a single score.

  Raises `Ecto.NoResultsError` if the Score does not exist.

  ## Examples

      iex> get_score!(123)
      %Score{}

      iex> get_score!(456)
      ** (Ecto.NoResultsError)

  """
  def get_score!(id), do: Repo.get!(Score, id)

  @doc """
  Creates a score.

  ## Examples

      iex> create_score(%{field: value})
      {:ok, %Score{}}

      iex> create_score(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_score(attrs) do
    %Score{}
    |> Score.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a score.

  ## Examples

      iex> update_score(score, %{field: new_value})
      {:ok, %Score{}}

      iex> update_score(score, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_score(%Score{} = score, attrs) do
    score
    |> Score.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a score.

  ## Examples

      iex> delete_score(score)
      {:ok, %Score{}}

      iex> delete_score(score)
      {:error, %Ecto.Changeset{}}

  """
  def delete_score(%Score{} = score) do
    Repo.delete(score)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking score changes.

  ## Examples

      iex> change_score(score)
      %Ecto.Changeset{data: %Score{}}

  """
  def change_score(%Score{} = score, attrs \\ %{}) do
    Score.changeset(score, attrs)
  end

  @doc """
  Creates or updates the score a judge gave to a project.

  A judge can only have one score per project, so if it already exists it is updated.
  """
  def upsert_score(judge_id, project_id, attrs) do
    score =
      Repo.get_by(Score, judge_id: judge_id, project_id: project_id) ||
        %Score{judge_id: judge_id, project_id: project_id}

    score
    |> Score.changeset(attrs)
    |> Repo.insert_or_update()
  end

  @doc """
  Returns all the scores given by a judge.
  """
  def scores_for_judge(judge_id) do
    Score
    |> where([s], s.judge_id == ^judge_id)
    |> Repo.all()
  end

  @doc """
  Returns all the scores given to a project.
  """
  def scores_for_project(project_id) do
    Score
    |> where([s], s.project_id == ^project_id)
    |> Repo.all()
  end
end
