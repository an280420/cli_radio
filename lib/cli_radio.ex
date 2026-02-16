defmodule CliRadio do
  @hardcoded_stations %{
    "1" => {"SomaFM Deep Space", "http://ice2.somafm.com/deepspaceone-128-mp3"},
    "2" => {"SomaFM Groove Salad", "http://ice1.somafm.com/groovesalad-128-mp3"}
  }

  @config_file "stations.json"

  def main(_args) do
    if System.find_executable("mpv") do
      IO.puts "--- Professional CLI Radio (Elixir) ---"
      stations = load_all_stations()
      loop(nil, stations)
    else
      IO.puts "Error: 'mpv' is not installed."
    end
  end

  defp load_all_stations do
    external_stations =
      if File.exists?(@config_file) do
        case File.read(@config_file) do
          {:ok, body} ->
            case Jason.decode(body) do
              {:ok, data} -> data
              _ -> %{}
            end
          _ -> %{}
        end
      else
        %{}
      end

    Map.merge(@hardcoded_stations, external_stations)
  end

  defp loop(current_port, stations) do
    IO.puts "\nAvailable stations:"
    stations
    |> Enum.sort()
    |> Enum.each(fn {key, val} ->
      name = if is_tuple(val), do: elem(val, 0), else: Enum.at(val, 0)
      IO.puts "  #{key}: #{name}"
    end)

    IO.puts "  q: Quit"
    input = IO.gets("\nSelect station > ") |> String.trim()

    case input do
      "q" ->
        stop_current(current_port)
        IO.puts "Goodbye!"

      key ->
        case Map.fetch(stations, key) do
          {:ok, val} ->
            {name, url} = if is_tuple(val), do: val, else: {Enum.at(val, 0), Enum.at(val, 1)}
            stop_current(current_port)
            IO.puts "\n[Playing] #{name}..."

            opts = "--no-video --really-quiet --network-timeout=10"
            port = Port.open({:spawn, "mpv #{opts} #{url}"}, [:binary])
            loop(port, stations)

          :error ->
            IO.puts "\n!!! Unknown command: #{key}"
            loop(current_port, stations)
        end
    end
  end

  defp stop_current(nil), do: :ok
  defp stop_current(port) do
    if Port.info(port), do: (try do Port.close(port) rescue _ -> :ok end)
    System.cmd("pkill", ["mpv"])
  end
end
