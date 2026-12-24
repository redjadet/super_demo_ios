# CI: xcode-27 runner reliability (2026-12-24)

## Problem

Hosted `xcode-27` jobs could fail without starting (`The job was not acquired by
Runner of type hosted even after multiple attempts`). Main run
[51549114042](https://github.com/redjadet/super_demo_ios/actions/runs/51549114042)
showed up to seven parallel mac jobs (lint, platform-builds, iphone-build, four UI
shards) competing for a small pool, plus short `timeout-minutes` on `lint` cancelling
work while still queued.

## Changes

- All mac jobs use literal `runs-on: xcode-27` (no `env.MACOS_RUNNER` indirection).
- Job concurrency group `ci-xcode27-${{ github.workflow }}-${{ github.ref }}`
  (`cancel-in-progress: false`) on every mac-using job so only one mac lane runs per
  ref at a time (UI shards capped at `max-parallel: 2`).
- Raised mac job timeouts (lint / iphone-build / platform-builds / single iphone: 90m;
  iphone-test shards: 60m).
- `iphone-build` and `platform-builds` wait for `lint`; `iphone-test` waits for
  `iphone-build` and `platform-builds` with explicit success gates (no treating
  cancelled as success).

## Docs

- [`ci-cd-map.md`](../ci-cd-map.md) — runner knob + serialized pool note.
