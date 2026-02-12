# Price (macOS)

A keyboard-first macOS command palette for market quotes and charts.

This project was vibe coded and implemented by Codex (GPT-5).

## Features
- Global shortcut: `Option + Space`
- Auto query with debounce while typing
- Supports coin name, symbol, EVM contract, and Solana contract
- Smart chart routing: TradingView for major/CEX-friendly assets, DEX chart for on-chain assets
- 24h trend sparkline in quote card
- Confirmation before opening chart in default browser

## Project Structure
- `Sources/Price/App`: app lifecycle and panel window management
- `Sources/Price/Core`: domain models and hotkey integration
- `Sources/Price/Services`: API clients and quote routing logic
- `Sources/Price/UI`: SwiftUI views and UI state models
- `Sources/Price/Support`: app helpers (panel behavior, icon generation, browser opener)
- `scripts`: packaging and pre-publish checks
- `docs`: roadmap and project notes

## Data Sources
- CoinGecko
- DexScreener
- TradingView (chart destination)

## Run
```bash
swift build
swift run Price
```

After launch, press `Option + Space` to open the panel.

## Package as .app
```bash
./scripts/package_app.sh
```

Output:
- `dist/Price.app`

Install locally:
```bash
cp -R dist/Price.app "$HOME/Applications/"
open "$HOME/Applications/Price.app"
```

## Open Source Release
- Full first-release checklist:
  - `docs/FIRST_RELEASE_CHECKLIST.md`

## GitHub Pre-Publish Checklist
1. Run checks:
```bash
./scripts/prepublish_check.sh
```
2. Ensure ignored local artifacts are not staged:
```bash
git status --short
```
3. Commit only source files (`Sources`, `Package.swift`, `README.md`, `scripts`, `docs`).
