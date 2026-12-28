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

## Hosted UI-test stability

On [52234196825](https://github.com/redjadet/super_demo_ios/actions/runs/52234196825)
the hosted image paired Xcode 27.3 with an iOS 27.2 simulator runtime, and every
UI shard hit `Timed out while evaluating UI query`. The same Xcode build passed
on the self-hosted Mac, which had the matching iOS 27.3 runtime.

- `tool/select_xcode.sh`: on CI, when the newest released Xcode's iOS Simulator
  SDK is newer than the newest installed standard iOS runtime, use the newest
  released Xcode of the same major that the runtime covers. The Xcode 27 floor
  is unchanged. `CI_DOWNLOAD_IOS_PLATFORM=1` keeps the newest Xcode.
- `UiTestSupport.waitForListOrCollection` polls collection view and table
  together, removing a fixed 30s wait for a table that iOS 27 does not expose.
- `openEngineeringDemo` drops the redundant `productionReadinessLoading`
  full-tree query; the dashboard list only renders once loading has finished.
- `testFeedAccessibilityChromeRowsAndRetry` resolves `refreshFeed` as a button
  before falling back to a full-tree query.

## Docs

- [`ci-cd-map.md`](../ci-cd-map.md) — hosted `xcode-27` for all mac lanes and
  runtime-matched Xcode selection.
