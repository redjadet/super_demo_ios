# CI: xcode-27 runner reliability (2026-12-24)

## Problem

Hosted `xcode-27` jobs could fail without starting (`The job was not acquired by
Runner of type hosted even after multiple attempts`). Main run
[51549114042](https://github.com/redjadet/super_demo_ios/actions/runs/51549114042)
showed many parallel mac jobs competing for a small pool, plus short
`timeout-minutes` on `lint` cancelling work while still queued.

On the self-hosted `sdi-xcode27` runner, `ruby/setup-ruby` with bundler-cache still
targeted `/Users/runner/hostedtoolcache` and failed on a normal Mac user account.

## Changes

- Same-repo mac lanes use self-hosted `runs-on: macbook-air-sdi` (Xcode 27 host;
  avoids `sdi-xcode27` runners without Xcode 27). Fork pull requests keep hosted
  `xcode-27`.
- Item and production-readiness unit tests compare against `String(localized:)`
  on self-hosted Turkish macOS; UI tests pin `en` via `-AppleLanguages` /
  `-AppleLocale` in `UiTestSupport.launchApplication` (not simulator defaults).
- Composite `setup-ios-ci`: hosted → `ruby/setup-ruby@v1`; self-hosted →
  `bundle config set --local path vendor/bundle` + `bundle install` (no hostedtoolcache).
- `platform-builds` and `iphone-build` wait for successful `lint` when code lanes
  run; `iphone-test` waits for `iphone-build` and `platform-builds`.
- Workflow-level concurrency only (`ci-${{ github.workflow }}-${{ github.ref }}`,
  PR cancel-in-progress). **No per-job mac concurrency groups.**
- Raised mac job timeouts (lint / iphone-build / platform-builds / single iphone: 90m;
  iphone-test shards: 60m).
- `release-smoke.yml` uses self-hosted gem install on `macbook-air-sdi`.

## Docs

- [`ci-cd-map.md`](../ci-cd-map.md) — runner labels, Ruby split, concurrency note.
