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

### License (Apache-2.0 redistribution)

Upstream **agent-browser** is **Apache License 2.0** (Copyright 2025 Vercel Inc.). Eidos repackages release binaries under the product name Surfari.

The formula ships:

- `$(brew --prefix surfari)/share/doc/surfari/LICENSE` — full Apache-2.0 text  
- `$(brew --prefix surfari)/share/doc/surfari/NOTICE` — attribution (Vercel + Eidos packaging)

Tap copies live under [`licenses/surfari/`](./licenses/surfari/). See also upstream [NOTICE](https://github.com/eidos-agi/surfari/blob/main/NOTICE) and [docs/EIDOS_UPGRADE.md](https://github.com/eidos-agi/surfari/blob/main/docs/EIDOS_UPGRADE.md).

“Vercel” / “agent-browser” marks are for attribution only; no endorsement is implied.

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

## Canonical formula name

Use **`eidos-agi/tap/surfari`**. Do **not** use Homebrew core `agent-browser` for the Eidos channel (that package tracks vercel-labs / npm).

Formula bumps: workflow **Bump surfari formula** (daily cron, `workflow_dispatch`, `repository_dispatch` type `surfari-release`).

