# plugscan

Inventory every audio plug-in installed on your Mac: size on disk, format, architecture, vendor, version, duplicates, and total footprint — in about a second, with an interactive terminal browser.

Built with [Blood](https://github.com/anomalyco/blood).

## Requirements

- macOS 15 or newer on Apple Silicon (arm64)
- No runtime or dependencies; the release binary is self-contained (links only `libSystem`)
- Release binaries are Developer ID signed and notarized by Apple

## Install (prebuilt)

Grab the latest release from [Releases](https://github.com/taylorazulai/plugscan/releases/latest).

### One-liner

```sh
mkdir -p ~/.local/bin
curl -fsSL https://github.com/taylorazulai/plugscan/releases/latest/download/plugscan-macos-arm64 \
  -o ~/.local/bin/plugscan
chmod +x ~/.local/bin/plugscan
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

Release binaries are signed with a Developer ID and notarized by Apple, so browser downloads pass Gatekeeper without the `xattr` workaround the older ad-hoc `v0.1.0` build needed. `SHA256SUMS.txt` is attached to each release if you want to verify downloads.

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

To produce a signed and notarized release binary (requires a Developer ID Application certificate and a stored `notarytool` keychain profile):

```sh
scripts/sign-notarize.sh plugscan
```

The script discovers the single installed Developer ID Application identity automatically; if more than one is installed, pass `SIGN_IDENTITY`. `NOTARY_PROFILE` overrides the keychain profile (default `plugscan-notary`).

Pushing a `v*` tag runs `.github/workflows/release.yml`, which tests the code, builds the release binary, imports the Developer ID certificate from GitHub Actions secrets into a temporary keychain, discovers the imported identity dynamically, signs and notarizes the binary, verifies it with Apple's Gatekeeper, and publishes the release. The job uses the `release` environment; its secrets are `APPLE_CERT_P12_BASE64`, `APPLE_CERT_P12_PASSWORD`, `ASC_API_KEY_P8_BASE64`, `ASC_KEY_ID`, and `ASC_ISSUER_ID`.

## License

MIT
