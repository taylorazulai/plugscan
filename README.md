# plugscan

Inventory every audio plug-in installed on your Mac: size on disk, format, architecture, vendor, version, duplicates, and total footprint — in about a second, with an interactive terminal browser.

Built with [Blood](https://github.com/anomalyco/blood).

## Requirements

- macOS 15 or newer on Apple Silicon (arm64)
- No runtime or dependencies; the release binary is self-contained (links only `libSystem`)

## Install (prebuilt)

Grab the latest release from [Releases](https://github.com/taylorazulai/plugscan/releases/latest).

### One-liner

```sh
mkdir -p ~/.local/bin
curl -fsSL https://github.com/taylorazulai/plugscan/releases/latest/download/plugscan-macos-arm64 \
  -o ~/.local/bin/plugscan
chmod +x ~/.local/bin/plugscan
xattr -d com.apple.quarantine ~/.local/bin/plugscan 2>/dev/null || true
~/.local/bin/plugscan --tui
```

Make sure `~/.local/bin` is on your `PATH` (or move the binary to `/usr/local/bin`).

### Manual

1. Download `plugscan-macos-arm64` from the [latest release](https://github.com/taylorazulai/plugscan/releases/latest).
2. Move it somewhere on your `PATH` and make it executable:
   ```sh
   mv ~/Downloads/plugscan-macos-arm64 ~/.local/bin/plugscan
   chmod +x ~/.local/bin/plugscan
   ```
3. The binary is ad-hoc signed, not notarized. If macOS blocks a browser download, clear the quarantine flag or allow it in System Settings → Privacy & Security:
   ```sh
   xattr -d com.apple.quarantine ~/.local/bin/plugscan
   ```

`SHA256SUMS.txt` is attached to each release if you want to verify downloads.

## Usage

```sh
plugscan                 # table of all plug-ins, largest first
plugscan --json          # machine-readable JSON report
plugscan --tui           # interactive terminal browser
plugscan /path/to/dir    # scan specific folders instead of the defaults
```

By default it scans the standard macOS plug-in locations:

- `/Library/Audio/Plug-Ins/{Components,VST3,VST,Digidesign}`
- `/Library/Application Support/Avid/Audio/Plug-Ins` (AAX)
- `~/Library/Audio/Plug-Ins/{Components,VST3,VST}`

### TUI controls

| Key | Action |
| --- | --- |
| `/` | Edit filter (matches name, vendor, format, arch, version) |
| `↑`/`↓`, `j`/`k` | Move selection |
| `PgUp`/`PgDn`, `g`/`G` | Page / jump to start or end |
| `s` `v` `n` `f` `a` | Sort by size, vendor, name, format, architecture |
| `r` | Reverse sort order |
| `Esc` | Clear filter; quit when no filter is active |
| `q` / `Ctrl-C` | Quit |

## Build from source

Install [Blood](https://github.com/anomalyco/blood) (macOS 15+ arm64, Clang 16+), then:

```sh
blood pkg lock
blood test
blood build --release plugscan.main -o plugscan
```

## License

MIT
