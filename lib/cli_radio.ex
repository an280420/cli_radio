defmodule CliRadio do
  @stations %{
    "1" => {"SomaFM Deep Space", "http://ice2.somafm.com/deepspaceone-128-mp3"},
    "2" => {"SomaFM Groove Salad", "http://ice1.somafm.com/groovesalad-128-mp3"},
    "3" => {"Swiss Jazz", "http://stream.srg-ssr.ch/m/rsj/mp3_128"},
    "4" => {"SomaFM Drone Zone", "http://ice1.somafm.com/dronezone-128-mp3"}
  }

  def main(_args) do
    if System.find_executable("mpv") do
      IO.puts "--- Professional CLI Radio (Elixir) ---"
      loop(nil)
    else
      IO.puts "Error: 'mpv' is not installed. Please install it first."
    end
  end

  defp loop(current_port) do
    IO.puts "\nAvailable stations:"
    @stations
    |> Enum.sort()
    |> Enum.each(fn {key, {name, _url}} ->
      IO.puts "  #{key}: #{name}"
    end)

    IO.puts "  q: Quit"

    input = IO.gets("\nSelect station > ") |> String.trim()

    case input do
      "q" ->
        stop_current(current_port)
        IO.puts "Goodbye!"

      _ ->
        case Map.fetch(@stations, input) do
          {:ok, {name, url}} ->
            stop_current(current_port)
            IO.puts "\n[Playing] #{name}..."

            opts = "--no-video --really-quiet --network-timeout=10 --user-agent='Mozilla/5.0'"
            port = Port.open({:spawn, "mpv #{opts} #{url}"}, [:binary])

            loop(port)

          :error ->
            IO.puts "\n!!! Unknown command: #{input}"
            loop(current_port)
        end
    end
  end

  defp stop_current(nil), do: :ok
  defp stop_current(port) do
    if Port.info(port) do
      try do
        Port.close(port)
      rescue
        _ -> :ok
      end
    end

    if System.find_executable("pkill") do
      System.cmd("pkill", ["mpv"])
    end
  end
end
