defmodule Ares.Companies do
  @moduledoc """
  The Companies context.
  """

  import Ecto.Query, warn: false
  alias Ares.Repo

  alias Ares.Companies.Company

  @doc """
  Returns the list of companies.

  ## Examples

      iex> list_companies()
      [%Company{}, ...]

  """
  def list_companies do
    Repo.all(Company)
  end

  @doc """
  Gets a single company.

  Raises `Ecto.NoResultsError` if the Company does not exist.

  ## Examples

      iex> get_company!(123)
      %Company{}

      iex> get_company!(456)
      ** (Ecto.NoResultsError)

  """
  def get_company!(id), do: Repo.get!(Company, id)

  @doc """
  Gets a single company, or `nil` if it does not exist (or the id is not a valid UUID).
  """
  def get_company(id) do
    case Ecto.UUID.cast(id) do
      {:ok, uuid} -> Repo.get(Company, uuid)
      :error -> nil
    end
  end

  @doc """
  Creates a company.

  ## Examples

      iex> create_company(%{field: value})
      {:ok, %Company{}}

      iex> create_company(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_company(attrs) do
    %Company{}
    |> Company.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a company.

  ## Examples

      iex> update_company(company, %{field: new_value})
      {:ok, %Company{}}

      iex> update_company(company, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_company(%Company{} = company, attrs) do
    company
    |> Company.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Updates a company logo.

  ## Examples

      iex> update_company_logo(company, %{logo: image})
      {:ok, %Company{}}

      iex> update_company_logo(company, %{logo: bad_image})
      {:error, %Ecto.Changeset{}}

  """
  def update_company_logo(%Company{} = company, attrs) do
    company
    |> Company.image_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Creates or updates a company.

  ## Examples

      iex> create_or_update_company(%Company{}, %{field: value})
      {:ok, %Company{}}

      iex> create_or_update_company(%Company{}, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_or_update_company(%Company{} = company, attrs) do
    company
    |> Company.changeset(attrs)
    |> Repo.insert_or_update()
  end

  @doc """
  Deletes a company.

  ## Examples

      iex> delete_company(company)
      {:ok, %Company{}}

      iex> delete_company(company)
      {:error, %Ecto.Changeset{}}

  """
  def delete_company(%Company{} = company) do
    Repo.delete(company)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking company changes.

  ## Examples

      iex> change_company(company)
      %Ecto.Changeset{data: %Company{}}

  """
  def change_company(%Company{} = company, attrs \\ %{}) do
    Company.changeset(company, attrs)
  end
end
