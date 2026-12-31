# warrendt/homebrew-tap

Personal Homebrew tap (`warrendt/tap`) for macOS menu bar apps.

## Installing Casks (Homebrew 6+ Tap Trust)

Homebrew 6.0+ requires explicitly trusting non-official taps, and Homebrew 7.x removed `--no-quarantine` so all installed apps pass standard macOS Gatekeeper checks.

Install an individual cask (trusts that cask automatically):

```bash
brew install --cask warrendt/tap/duobar
```

Or tap and trust the full tap once:

```bash
brew tap warrendt/tap
brew trust warrendt/tap
brew install --cask duobar
```

## Casks

| Cask | App Bundle | Version | Min macOS | Arch | Status |
| --- | --- | --- | --- | --- | --- |
| `duobar` | `DuoBar.app` | `1.4.2` | 13 (Ventura) | universal | **Live** — Developer ID signed, notarized, stapled |
| `containerbar` | `ContainerBar.app` | `0.1.0` | 15 (Sequoia) | `arm64` | **Needs upstream re-release** — `v0.1.0` is ad-hoc signed and rejected by Gatekeeper |
| `stressbar` | `StressBar.app` | `0.1.0` | 27 (Golden Gate) | `arm64` | **Live** — Developer ID signed, notarized, stapled |
| `chezbar` | `chezmoi-bar.app` | `0.2.0` | 15 (Sequoia) | `arm64` | **Live** — Developer ID signed, notarized, stapled |
| `docvoice` | `DocVoice.app` | `1.3.0` | 14 (Sonoma) | `arm64` | **Live** — Developer ID signed, notarized, stapled |
| `dashtouch` | `Dashtouch.app` | `0.1.2` | 15 (Sequoia) | `arm64` | **Live** — Developer ID signed, notarized, stapled |

### StressBar
Menu bar heart-rate stress monitor and meeting-correlation tracker (`dev.wdt.stressbar`).

### ChezBar
Menu bar status monitor and safe actions for `chezmoi` dotfiles (`dev.waza.chezmoi-bar`, installs `chezmoi-bar.app`, depends on the `chezmoi` formula).

### DocVoice
Menu bar document reader with neural text-to-speech (`com.warren.docvoice`).

### Dashtouch
Menu bar controls for an ESP32-S3 fingerprint reader (`com.dashtouch.menubar`).
Before uninstalling or upgrading, turn off the built-in helper and menu app login options in **Dashtouch > Settings > General**.

## Release Asset Hosting for Private Source Repos

`stressbar`, `chezbar`, and `DocVoice` live in private GitHub repositories, which unauthenticated `brew install --cask` cannot download from. Their signed, notarized macOS release archives are published as GitHub Releases directly on this public `warrendt/homebrew-tap` repo using per-app release tags:

- `stressbar-v<version>` → `StressBar-<version>-macos-arm64.zip`
- `chezbar-v<version>` → `chezmoi-bar-<version>-macos-arm64.zip`
- `docvoice-v<version>` → `DocVoice-<version>-macos-arm64.zip`

## Signing, Notarization & Release Workflow

Every cask distributed here must be Developer ID signed (`Developer ID Application: Warren du Toit (DN6262TE7P)`), built with hardened runtime + secure timestamp, notarized with `xcrun notarytool`, and stapled with `xcrun stapler`.

### One-time `notarytool` Keychain Setup

Create an App Store Connect API key (Developer role) and store it once in your macOS Keychain:

```bash
xcrun notarytool store-credentials "wdt-notary" \
  --key /path/to/AuthKey_<KEY_ID>.p8 \
  --key-id "<KEY_ID>" \
  --issuer "<ISSUER_UUID>"
```

### Packaging a Release Archive

Build the `.app` with each app's packaging script, then run `scripts/release-cask-app.sh`:

```bash
scripts/release-cask-app.sh \
  --app "/path/to/MyApp.app" \
  --name MyApp \
  --version 0.1.0 \
  --arch arm64 \
  --format zip \
  --notary-profile wdt-notary \
  --out-dir ./release-out
```

Then publish the generated `.zip` and `.zip.sha256` to `warrendt/homebrew-tap` under `<cask>-v<version>`, update `version` and `sha256` in `Casks/<cask>.rb`, and verify with:

```bash
brew style warrendt/tap
brew audit --cask --strict --new --online warrendt/tap/<cask>
```

A reusable GitHub Actions template for automated CI signing, notarization, and publishing is in `docs/release-workflow-template.yml`.
