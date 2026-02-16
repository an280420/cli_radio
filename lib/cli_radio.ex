defmodule CliRadio do
  @stations %{
    "1" => {"Classic FM", "http://icecast.classicfm.com/classicfm"},
    "2" => {"SomaFM", "http://ice1.somafm.com/groovesalad-128-mp3"},
    "3" => {"Swiss Jazz", "http://stream.srg-ssr.ch/m/rsj/mp3_128"}
  }

  def main(_args) do
    IO.puts "--- Professional CLI Radio (Elixir) ---"
    loop(nil)
  end

  defp loop(current_container) do
    IO.puts "\nSelect: 1-3 or q (quit)"
    input = IO.gets("> ") |> String.trim()

    case input do
      "q" ->
        stop_current(current_container)
        IO.puts "Bye!"

      _ ->
        case Map.fetch(@stations, input) do
          {:ok, {name, url}} ->
            stop_current(current_container)
            IO.puts "Playing #{name}..."
            {:ok, pid} = MuonTrap.Daemon.start_link("mpv", ["--no-video", "--really-quiet", url])
            loop(pid)

          :error ->
            IO.puts "Unknown command"
            loop(current_container)
        end
    end
  end

  defp stop_current(nil), do: :ok
  defp stop_current(pid) do
    GenServer.stop(pid)
  end
end
