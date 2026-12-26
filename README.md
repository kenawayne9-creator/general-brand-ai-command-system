# General Brand AI Command System

Work for the General Brand AI setup (PENN, Ollama on the Mac Mini, Claude and ChatGPT) and the generalbrandco.com store.

## What's here

- `scripts/penn_diagnostics.sh`: Phase 1 check of the Mac Mini. It only reads and changes nothing. Run it on the Mac Mini and keep the output:
  `bash scripts/penn_diagnostics.sh > ~/penn_report.txt 2>&1`
  Token and key values are masked in its output.
- `scripts/site_screenshots.js`: takes phone and laptop screenshots of generalbrandco.com and checks the menu and membership buttons. Needs Node and Playwright:
  `node scripts/site_screenshots.js`
- `site-check/`: screenshots of the live site from Dec 26, 2026.
- `docs/2026-12-26-site-changes.md`: what was changed on the store, and what's still open.

## Status

- The Mac Mini diagnostics haven't been run yet, so nothing about PENN, Hermes, Ollama or the agents is verified.
- No API keys, passwords or `.env` files belong in this repository.
