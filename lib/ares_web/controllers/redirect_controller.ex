defmodule AresWeb.RedirectController do
  use AresWeb, :controller

  @doc """
  Redirects to `conn.assigns.to`, keeping any `*rest` path segments and the
  query string.
  """
  def show(conn, params) do
    rest =
      Enum.map(Map.get(params, "rest", []), fn seg -> URI.encode(seg, &URI.char_unreserved?/1) end)

    path = Enum.join([conn.assigns.to | rest], "/")

    redirect(conn,
      to: if(conn.query_string == "", do: path, else: "#{path}?#{conn.query_string}")
    )
  end
end
