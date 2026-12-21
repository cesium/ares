defmodule Ares.Repo.Seeds.Schedule do
  @moduledoc """
  Placeholder schedule so the Cronograma screen has data in development.
  The real schedule must be added by the organisation.
  """

  alias Ares.Schedule

  def run do
    case Schedule.list_events() do
      [] ->
        seed_events()

      _ ->
        Mix.shell().error("Found schedule events, aborting seeding schedule.")
    end
  end

  defp seed_events do
    events = [
      {:other, ~U[2027-02-02 09:30:00Z], ~U[2027-02-02 10:00:00Z], "Receção e check-in",
       "Átrio principal", "Organização"},
      {:talk, ~U[2027-02-02 10:00:00Z], ~U[2027-02-02 10:30:00Z], "Abertura das OE",
       "Auditório A", "Organização"},
      {:workshop, ~U[2027-02-02 10:30:00Z], ~U[2027-02-02 11:30:00Z], "Team building",
       "Sala 1", "Organização"},
      {:challenge, ~U[2027-02-02 11:30:00Z], ~U[2027-02-02 12:30:00Z], "Quiz de classificação",
       "Auditório A", "Organização"},
      {:break, ~U[2027-02-02 12:30:00Z], ~U[2027-02-02 13:30:00Z], "Pausa para almoço",
       "Cantina", "Organização"},
      {:challenge, ~U[2027-02-02 13:30:00Z], ~U[2027-02-02 14:00:00Z],
       "Escolha dos desafios", "Auditório A", "Organização"},
      {:challenge, ~U[2027-02-02 14:00:00Z], nil, "Arranque das 24 horas de competição",
       "Laboratórios", "Equipa técnica"},
      {:fair, ~U[2027-02-02 15:00:00Z], ~U[2027-02-02 18:00:00Z], "Feira de empregos",
       "Átrio principal", "IEEE UMinho SB"},
      {:challenge, ~U[2027-02-03 13:30:00Z], nil, "Fim da competição e entrega das soluções",
       "Laboratórios", "Organização"},
      {:talk, ~U[2027-02-03 14:30:00Z], ~U[2027-02-03 16:30:00Z], "Avaliação pelo júri",
       "Salas de apresentação", "Júri"},
      {:talk, ~U[2027-02-03 17:00:00Z], ~U[2027-02-03 18:00:00Z],
       "Cerimónia de encerramento e vencedores", "Auditório A", "Organização"}
    ]

    for {category, starts_at, ends_at, title, location, host} <- events do
      attrs = %{
        category: category,
        starts_at: starts_at,
        ends_at: ends_at,
        title: title,
        location: location,
        host: host
      }

      case Schedule.create_event(attrs) do
        {:ok, event} ->
          Mix.shell().info("Created schedule event #{event.title}")

        {:error, changeset} ->
          Mix.shell().error("Error creating event: " <> Kernel.inspect(changeset.errors))
      end
    end
  end
end

Ares.Repo.Seeds.Schedule.run()
