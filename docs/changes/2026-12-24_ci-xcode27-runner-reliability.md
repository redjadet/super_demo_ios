# CI: xcode-27 runner reliability (2026-12-24)

## Problem

Hosted `xcode-27` jobs could fail without starting (`The job was not acquired by
Runner of type hosted even after multiple attempts`). Main run
[51549114042](https://github.com/redjadet/super_demo_ios/actions/runs/51549114042)
showed many parallel mac jobs competing for a small pool, plus short
`timeout-minutes` on `lint` cancelling work while still queued.

On the self-hosted `sdi-xcode27` runner, `ruby/setup-ruby` with bundler-cache still
targeted `/Users/runner/hostedtoolcache` and failed on a normal Mac user account.

Self-hosted UI shards also saw first-launch Turkish tab bars (`Kontrol Paneli`)
when `-AppleLanguages` / `-testLanguage` did not apply, so `dashboardTab` lookup
failed before English labels appeared on later launches in the same shard.

Per-job `setup-ios-ci` restored multi‑GB GitHub Actions caches (Flutter SDK,
pub, Homebrew, SwiftPM/Flutter embed) even though those tools already exist on
the self-hosted MacBook Air, dominating sequential wall time.

## Changes

- Same-repo mac lanes use self-hosted `runs-on: macbook-air-sdi` (Xcode 27 host;
  avoids `sdi-xcode27` runners without Xcode 27). Fork pull requests keep hosted
  `xcode-27`.
- Item and production-readiness unit tests compare against `String(localized:)`
  on self-hosted Turkish macOS; UI tests pin English via simulator
  `Apple Global Domain` in `bin/ci-iphone-test.sh`
  (`tool/ci_simulator_pin_english_locale.sh`), plus `-AppleLanguages` /
  `-AppleLocale` in `UiTestSupport.launchApplication`, and Turkish tab-label
  fallbacks in `openTab` when identifiers are missing on first launch.
- `setup-ios-ci`: on `runner.environment == 'self-hosted'`, skip GitHub Actions
  cache digests/restore/save for Homebrew, SwiftPM, and Flutter embed; prefer a
  local Flutter SDK (no `flutter-action` multi‑GB restore); use a persistent
  home Bundler path with `bundle check`. Hosted `xcode-27` (fork PR) cache
  behavior is unchanged.
- Composite `setup-ios-ci`: hosted → `ruby/setup-ruby@v1`; self-hosted →
  Bundler install under `~/.cache/super_demo_ios/vendor-bundle` (no hostedtoolcache).
- `platform-builds` and `iphone-build` wait for successful `lint` when code lanes
  run; `iphone-test` waits for `iphone-build` and `platform-builds`.
- Workflow-level concurrency only (`ci-${{ github.workflow }}-${{ github.ref }}`,
  PR cancel-in-progress). **No per-job mac concurrency groups.**
- Raised mac job timeouts (lint / iphone-build / platform-builds / single iphone: 90m;
  iphone-test shards: 60m).
- `release-smoke.yml` uses self-hosted gem install on `macbook-air-sdi`.

## Docs

- [`ci-cd-map.md`](../ci-cd-map.md) — runner labels, Ruby split, concurrency note.
