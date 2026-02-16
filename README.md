# CliRadio 📻

A lightweight, terminal-based internet radio player written in **Elixir**. It uses the **mpv** engine to stream music, providing a robust and minimalist listening experience directly from your CLI.

## Features
- **Plug & Play**: Use the pre-compiled binary for instant access.
- **Persistent Core**: Two high-quality SomaFM stations are hardcoded as a fallback.
- **Fully Customizable**: Expand your station list via the included `stations.json`.
- **Clean Exit**: No ghost processes—Elixir ensures `mpv` is killed when you switch stations or quit.

## Prerequisites
Requires Erlang/OTP installed on your system.
Regardless of how you run the app, you must have **mpv** installed:

- **macOS**: `brew install mpv`
- **Linux**: `sudo apt install mpv`
- **Windows**: `choco install mpv`

---

## How to Run

### Simple Start (Using the Binary)
The fastest way to get the radio playing.

1. Download the `cli_radio` executable and `stations.json` from this repository.
2. Ensure they are in the same folder.
3. Make the file executable and run:
   ```bash
   chmod +x cli_radio

   ./cli_radio
   ```


## Configuration

The application automatically merges its internal core stations with the ones found in stations.json.
To add more stations, simply edit the stations.json file

## License
MIT