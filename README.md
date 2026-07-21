# homebrew-tap

Homebrew tap for Eidos AGI packages.

## Surfari (browser CLI)

Eidos-AGI Surfari — prebuilt release binaries from [`eidos-agi/surfari`](https://github.com/eidos-agi/surfari), installed as `surfari` (not the core formula `agent-browser`).

```bash
brew tap eidos-agi/tap
brew install surfari

# or one-liner
brew install eidos-agi/tap/surfari

surfari --version
surfari install          # Chrome for Testing (first time)
brew upgrade surfari     # brew-native upgrade path
```

This channel downloads GitHub release assets (`agent-browser-*`) and renames them to **`surfari`**. It does **not** use npm.

See also: [eidos-agi/surfari docs/EIDOS_UPGRADE.md](https://github.com/eidos-agi/surfari/blob/main/docs/EIDOS_UPGRADE.md)

### Maintainers

Bump the formula to a new release:

```bash
./scripts/bump-surfari.sh           # latest
./scripts/bump-surfari.sh v0.32.2   # pin
```

Or run the **Bump surfari formula** workflow (dispatch / daily / `repository_dispatch` type `surfari-release`).

## Other formulae

- `space-hog`
- `apple-a-day`
