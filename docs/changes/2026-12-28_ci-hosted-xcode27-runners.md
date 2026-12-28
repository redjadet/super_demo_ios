# CI: restore hosted xcode-27 runners (2026-12-28)

## Problem

Same-repo mac lanes were pinned to self-hosted `macbook-air-sdi` in #123. That
runner was removed, so main CI
([51682796952](https://github.com/redjadet/super_demo_ios/actions/runs/51682796952))
failed waiting for a runner and every future `main` push would hang.

## Changes

- `.github/workflows/ci.yml`: every mac job defaults to hosted `runs-on: xcode-27`
  (docs-only bypasses still use `ubuntu-latest`).
- Same-repo main/PR can set repo variable `SDI_MACOS_RUNNER` (e.g. `sdi-xcode27`)
  to route onto self-hosted Macs when the hosted pool is starved. Fork PRs always
  stay on hosted `xcode-27`. `vars.*` is used in `runs-on` (GHA rejects `env.*`).
- `.github/workflows/release-smoke.yml`: stays on hosted `xcode-27` +
  `ruby/setup-ruby@v1` (not switched by `SDI_MACOS_RUNNER`).
- Keep #123 reliability work that still helps on hosted runners: simulator
  English locale pin, locale-safe unit/UI lookups, lint-gated build lanes,
  longer timeouts, UI `max-parallel: 2`, and hosted-path `setup-ios-ci` caches.
- Composite `setup-ios-ci` still gates self-hosted Ruby/Flutter/cache skips so
  `sdi-xcode27` hosts use Homebrew Ruby + `~/.cache/super_demo_ios/vendor-bundle`,
  prefer `~/Flutter_SDK`, and skip multi‑GB GHA cache restores.

## Hosted UI-test stability

On [52234196825](https://github.com/redjadet/super_demo_ios/actions/runs/52234196825)
the hosted image paired Xcode 27.3 with an iOS 27.2 simulator runtime, and every
UI shard hit `Timed out while evaluating UI query`. The same Xcode build passed
on the self-hosted Mac, which had the matching iOS 27.3 runtime.

- `tool/select_xcode.sh`: on CI, when the newest released Xcode's iOS Simulator
  SDK is newer than the newest installed standard iOS runtime, use the newest
  released Xcode of the same major that the runtime covers. The Xcode 27 floor
  is unchanged. `CI_DOWNLOAD_IOS_PLATFORM=1` keeps the newest Xcode.
- Also considers the active `xcode-select -p` `.app` when it lives outside
  `/Applications` (Mac mini keeps Xcode 27.3 on Lacie while
  `/Applications/Xcode.app` is a dangling 27.2 symlink).
- `UiTestSupport.waitForListOrCollection` polls collection view and table
  together, removing a fixed 30s wait for a table that iOS 27 does not expose.
- `openEngineeringDemo` drops the redundant `productionReadinessLoading`
  full-tree query; the dashboard list only renders once loading has finished.
- `testFeedAccessibilityChromeRowsAndRetry` resolves `refreshFeed` as a button
  before falling back to a full-tree query.

## Docs

- [`ci-cd-map.md`](../ci-cd-map.md) — hosted default, `SDI_MACOS_RUNNER` opt-in,
  runtime-matched / xcode-select Xcode selection.
