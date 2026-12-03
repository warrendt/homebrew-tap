# warrendt/homebrew-tap

Personal Homebrew tap for macOS apps.

## Installation

### Option 1: Install a single cask directly (recommended)

On Homebrew 7+, installing with a fully qualified `tap/cask` name automatically trusts that cask:

```bash
brew install --cask warrendt/tap/containerbar
brew install --cask warrendt/tap/duobar
```

### Option 2: Tap and trust the whole tap

Homebrew 7 requires explicit user trust for third-party taps (only official `Homebrew/*` taps are implicitly trusted). If you tap first and want to install by short name or run `brew upgrade` without trust prompts:

```bash
brew tap warrendt/tap
brew trust warrendt/tap
```

Then install any cask normally:

```bash
brew install --cask containerbar
brew install --cask duobar
```

## Available Casks

| Cask | Description | Requirements | Signing |
| --- | --- | --- | --- |
| `containerbar` | Menu bar app for Apple container | Apple Silicon (`arm64`), macOS Sequoia+ | Ad-hoc signed (not notarized) |
| `duobar` | Menu bar indicator for battery, network, and volume | macOS Ventura+ | Developer ID signed & notarized |

### Gatekeeper note for unsigned / ad-hoc signed apps

For apps that are not notarized by Apple (such as `containerbar`), pass `--no-quarantine` on install or clear the quarantine attribute after installation:

```bash
brew install --cask --no-quarantine warrendt/tap/containerbar
# or after install:
xattr -cr /Applications/ContainerBar.app
```
