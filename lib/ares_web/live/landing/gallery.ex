defmodule AresWeb.LandingLive.Gallery do
  use AresWeb, :landing_view

  import AresWeb.Components.Page

  @impl true
  def mount(_params, _session, socket) do
    images =
      :ares
      |> Application.app_dir("priv/static/images/gallery")
      |> Path.join("*")
      |> Path.wildcard()
      |> Enum.filter(&(String.downcase(Path.extname(&1)) in ~w(.jpg .jpeg .png .webp)))
      # phx.digest writes fingerprinted copies (NAME-<md5>.ext) next to the originals
      |> Enum.reject(&Regex.match?(~r/-[0-9a-f]{32}\.\w+$/, &1))
      |> Enum.sort()
      |> Enum.map(&Path.join("/images/gallery", Path.basename(&1)))

    {:ok, assign(socket, :images, images)}
  end

  defp tile_class(i, count) when i == count - 1 do
    ["col-span-2 lg:col-span-full", rem(i, 8) == 0 && "row-span-2"]
  end

  defp tile_class(i, _count) do
    [
      rem(i, 8) == 0 && "col-span-2 row-span-2",
      rem(i, 8) == 4 && "col-span-2",
      case rem(i, 16) do
        0 -> "lg:col-span-4"
        n when n in [4, 11] -> "lg:col-span-4"
        8 -> "lg:col-start-3 lg:col-span-4"
        _ -> "lg:col-span-2"
      end
    ]
  end
end
