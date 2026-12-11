# Change — SwiftFormat pin 0.64.8

**Date:** 2026-12-11

PR #119 CI ([run 48776010051](https://github.com/redjadet/super_demo_ios/actions/runs/48776010051))
failed on Checklist · lint, platform builds, and iPhone build during
`tool/ensure_lint_tool_pins.sh`: runners had SwiftFormat **0.64.7**, `brew upgrade`
resolved to Homebrew stable **0.64.8**, which did not match pin **0.64.5**.

Bump `EXPECTED_SWIFTFORMAT_VERSION` (and Brewfile / `docs/code-style.md`
comments) to **0.64.8**, matching current Homebrew stable on hosted runners.

SwiftFormat 0.64.8 also re-wraps two `#if os(macOS)` `.foregroundStyle(...)`
modifier calls in `superDemoApp/Features/Feed/Presentation/FeedView.swift`
(wrap + indent rules; whitespace-only, no behavior change), so that file is
reformatted to satisfy the lint gate.

## Proof

- Tip CI red: [run 48776010051](https://github.com/redjadet/super_demo_ios/actions/runs/48776010051)
  (`SwiftFormat 0.64.5 required after brew sync, got 0.64.8`)
- CI on this PR after the bump.
