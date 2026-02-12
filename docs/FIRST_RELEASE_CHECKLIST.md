# First Open-Source Release Checklist

## 0) Pre-flight
- [ ] Confirm app runs locally:
```bash
swift run Price
```
- [ ] Confirm prepublish checks pass:
```bash
./scripts/prepublish_check.sh
```

## 1) Repository Metadata
- [ ] Repository name: `price`
- [ ] Short description (suggested):
  - `A keyboard-first macOS command palette for crypto quotes and chart routing.`
- [ ] Topics (suggested):
  - `macos`, `swift`, `swiftui`, `crypto`, `tradingview`, `menu-bar`, `command-palette`

## 2) License
- [ ] Add a license file (`MIT` recommended for this project style).
- [ ] Example (GitHub UI): `Add file` -> `Create new file` -> `LICENSE` -> choose MIT template.

## 3) README polish
- [ ] Keep install/run/packaging steps up to date.
- [ ] Add at least one screenshot/GIF under a `Preview` section.

## 4) Build distributable app
- [ ] Build `.app` bundle:
```bash
./scripts/package_app.sh
```
- [ ] Verify output exists:
```bash
ls -la dist/Price.app
```

## 5) Commit and tag
- [ ] Stage source-only files:
```bash
git add Sources Package.swift README.md docs scripts .gitignore
```
- [ ] Create initial release commit:
```bash
git commit -m "feat: initial public MVP release"
```
- [ ] Tag first version:
```bash
git tag -a v0.1.0 -m "Price v0.1.0"
```

## 6) Push
- [ ] Push branch:
```bash
git push origin <your-branch>
```
- [ ] Push tag:
```bash
git push origin v0.1.0
```

## 7) GitHub Release (template)
Use this as the release notes body:

```md
## Price v0.1.0

### Highlights
- Keyboard-first macOS command palette (`Option + Space`)
- Auto quote lookup for coin name, symbol, EVM contract, and Solana contract
- Smart chart routing (TradingView / DEX)
- 24h change + 24h trend sparkline
- Default browser chart opening with confirmation

### Packaging
- Local `.app` bundle via `./scripts/package_app.sh`

### Notes
- Current scope focuses on crypto assets.
- Stocks/index support is planned in roadmap.
```

## 8) Screenshot checklist
- [ ] Idle panel (empty state)
- [ ] BTC query result (TV route)
- [ ] Contract query result (DEX route)
- [ ] 24h sparkline visible

## 9) Security/Privacy sanity check
- [ ] No local absolute paths in docs/code comments.
- [ ] No secrets or private keys in repository.
- [ ] No local build artifacts committed (`.build/`, `dist/`).
