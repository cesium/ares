defmodule Ares.Repo.Seeds.Companies do

  alias Ares.Companies

  def run do
    case Companies.list_companies() do
      [] ->
        seed_companies()
      _  ->
        Mix.shell().error("Found companies, aborting seeding companies.")
    end
  end

  defp seed_companies do
    areas = ["Software", "Energia", "Telecomunicações", "Automação", "Consultoria"]

    for {type, index} <-
          Enum.with_index([:sponsor, :sponsor, :sponsor, :partner, :partner], 1) do
      attrs = %{
        name: "Company #{System.unique_integer([:positive])}",
        url: "https://company-#{System.unique_integer([:positive])}.example.com",
        type: type,
        area: Enum.at(areas, index - 1),
        location: "Stand A#{index}",
        fair_time: "1#{index + 3}:00",
        description: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam at ultricies risus. Morbi tristique molestie ex ac auctor. Nunc pretium velit ac sagittis maximus. Sed fermentum, est sit amet pulvinar accumsan, augue nulla placerat nisl, id accumsan sapien magna ut leo. Duis eleifend, turpis sed viverra rutrum, risus neque molestie tellus, in ultrices est ipsum at erat. Etiam faucibus, ante at efficitur faucibus, sem sapien semper mauris, at tempor neque enim ut mauris. Mauris tellus mauris, dictum at tincidunt ac, accumsan eu enim. Proin viverra massa suscipit, dapibus erat a, eleifend diam. Duis ut tempus eros. Pellentesque dignissim lobortis velit, ut ultrices velit egestas molestie. Donec semper aliquet massa, ut molestie magna vulputate nec. Cras iaculis vulputate neque, ac congue nisi consectetur et.\n Curabitur neque turpis, euismod tempor sem sit amet, lobortis molestie mi. Fusce scelerisque orci in leo suscipit porttitor. Pellentesque rutrum dui sit amet ex faucibus, id faucibus est bibendum. Suspendisse nec gravida risus, at sodales nibh. Mauris ultricies nisl vel enim vulputate, nec tristique dui auctor. Praesent elementum turpis quis odio placerat viverra. Praesent in rutrum odio. Integer imperdiet ornare laoreet. In hac habitasse platea dictumst."
      }

      case Companies.create_company(attrs) do
        {:ok, company} ->
          Mix.shell().info("Created company #{company.name}")

        {:error, changeset} ->
          Mix.shell().error("Error creating company: " <> Kernel.inspect(changeset.errors))
      end
    end
  end
end

Ares.Repo.Seeds.Companies.run()
