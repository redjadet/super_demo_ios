# CI: restore hosted xcode-27 runners (2026-12-28)

## Problem

Same-repo mac lanes were pinned to self-hosted `macbook-air-sdi` in #123. That
runner was removed, so main CI
([51682796952](https://github.com/redjadet/super_demo_ios/actions/runs/51682796952))
failed waiting for a runner and every future `main` push would hang.

## Changes

- `.github/workflows/ci.yml`: every mac job uses hosted `runs-on: xcode-27`
  (docs-only bypasses still use `ubuntu-latest`).
- `.github/workflows/release-smoke.yml`: `xcode-27` + `ruby/setup-ruby@v1`
  again (no self-hosted Bundler path).
- Keep #123 reliability work that still helps on hosted runners: simulator
  English locale pin, locale-safe unit/UI lookups, lint-gated build lanes,
  longer timeouts, UI `max-parallel: 2`, and hosted-path `setup-ios-ci` caches.
- Composite `setup-ios-ci` still gates self-hosted Ruby/Flutter/cache skips so
  a future self-hosted label would not break; default path is hosted.

## Docs

- [`ci-cd-map.md`](../ci-cd-map.md) — hosted `xcode-27` for all mac lanes.
