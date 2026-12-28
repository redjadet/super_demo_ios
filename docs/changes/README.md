# Changes

Record durable implementation notes after meaningful changes.

## Entries

- [`2026-12-28_ci-hosted-xcode27-runners.md`](2026-12-28_ci-hosted-xcode27-runners.md)
  — Hosted `xcode-27` default; optional `SDI_MACOS_RUNNER`; runtime/`xcode-select` Xcode pick.
- [`2026-12-24_ci-xcode27-runner-reliability.md`](2026-12-24_ci-xcode27-runner-reliability.md)
  — Self-hosted pin + locale/UI hardenings when hosted `xcode-27` pool stalled (#123).
- [`2026-12-11_swiftformat-0-64-8-pin.md`](2026-12-11_swiftformat-0-64-8-pin.md)
  — Bump SwiftFormat pin to 0.64.8 (Homebrew stable; fix PR #119 CI pin gate).
- [`2026-11-13_offline-first-article-gaps.md`](2026-11-13_offline-first-article-gaps.md)
  — Warm Feed cache peek, last-synced chrome, 8s fail-fast timeout (article gaps).
- [`2026-11-12_portfolio-demo-polish.md`](2026-11-12_portfolio-demo-polish.md)
  — Feed empty AX parity; Dashboard nav title; README Light screenshot honesty.
- [`2026-11-10_ui1-storekit-early-ax.md`](2026-11-10_ui1-storekit-early-ax.md)
  — ui-1: StoreKit after deep links; typed prefix waits (Xcode 27.2 AX hang).
- [`2026-11-10_xcode-27-2-mac-new-item.md`](2026-11-10_xcode-27-2-mac-new-item.md)
  — Xcode 27.2 local verify; Mac ⌘N replaces New Window; UITesting window pin.
- [`2026-11-05_swiftformat-0-64-5-pin.md`](2026-11-05_swiftformat-0-64-5-pin.md)
  — Bump SwiftFormat pin to 0.64.5 (Homebrew stable; fix tip CI pin gate).
- [`2026-11-05_adr-agent-retrieval-protocol.md`](2026-11-05_adr-agent-retrieval-protocol.md)
  — ADR load + conflict ask protocol for agents/reviewers (harness gap; ADRs 0001–0005 unchanged).
- [`2026-10-23_prefer-standard-runtime-over-duo.md`](2026-10-23_prefer-standard-runtime-over-duo.md)
  — Prefer 27.0 + 17e/standard over exotic-only 27.1 Duo (PosterBoard).
- [`2026-10-23_ci-ui2-siwa-before-hostbridge.md`](2026-10-23_ci-ui2-siwa-before-hostbridge.md)
  — ui-2: SIWA before HostBridge (CI Accessibility query flake).
- [`2026-10-23_swiftformat-0-64-1-pin.md`](2026-10-23_swiftformat-0-64-1-pin.md)
  — Bump SwiftFormat pin to 0.64.1 (Homebrew stable; tip CI pin gate).
- [`2026-10-22_dashboard-taskgroup-fanout.md`](2026-10-22_dashboard-taskgroup-fanout.md)
  — Composite Dashboard sample∥remote via TaskGroup; cancel-child unit proof.
- [`2026-10-21_ui1-deeplink-single-launch.md`](2026-10-21_ui1-deeplink-single-launch.md)
  — ui-1 deep links use one `-UITesting` launch; CI verification catalog.
- [`2026-10-13_docs-polish-technical-reviewer.md`](2026-10-13_docs-polish-technical-reviewer.md)
  — Technical-reviewer prose polish; AI typing vs ownership framing; workspace
  layout fact fix.
- [`2026-10-09_portfolio-evidence.md`](2026-10-09_portfolio-evidence.md)
  — `docs/EVIDENCE.md` for technical reviewers; README/portfolio links; role + scope.
- [`2026-10-08_ci-ui2-launch-timeout-retry.md`](2026-10-08_ci-ui2-launch-timeout-retry.md)
  — Retry iPhone UI shards on `Timed out while launching application`.
- [`2026-10-08_macos-desktop-polish.md`](2026-10-08_macos-desktop-polish.md)
  — Native Mac window, scene-focused menus, keyboard editing, safe deletion,
  Light/Dark screenshots, and portfolio walkthrough.
- [`2026-10-08_readme-iphone-screenshot-equal-width.md`](2026-10-08_readme-iphone-screenshot-equal-width.md)
  — README iPhone gallery equal `width="220"`; MD033 allows `img`.
- [`2026-10-08_ci-ui1-deeplink-launch-flake.md`](2026-10-08_ci-ui1-deeplink-launch-flake.md)
  — ui-1 deep-link cases first; process-ID flake retry; one soft relaunch.
- [`2026-10-08_macos-portfolio-demo.md`](2026-10-08_macos-portfolio-demo.md)
  — Native macOS demo path: CI unsigned compile-proof, local run, honesty.
- [`2026-10-08_agent-customization-layers.md`](2026-10-08_agent-customization-layers.md)
  — Cursor/Codex layer chooser; CI/docs skills; workspace `.cursorignore` install.
- [`2026-10-08_watch-tv-portfolio-demo.md`](2026-10-08_watch-tv-portfolio-demo.md)
  — Native companion navigation, safe sample states, freshness/concurrency
  fixes, app icons, hosted regression tests, and offline walkthrough.
- [`2026-10-08_self-improving-agent-loop.md`](2026-10-08_self-improving-agent-loop.md)
  — Post-run learn/reflect/memory/skill loop; file memory honesty; map links.
- [`2026-10-08_agent-dev-tools.md`](2026-10-08_agent-dev-tools.md)
  — Optional agent wrappers for xcsift / SF Symbols 27 / RocketTrace + smoke.
- [`2026-10-08_ci-watch-retry-ui2-launch-order.md`](2026-10-08_ci-watch-retry-ui2-launch-order.md)
  — watch/tvOS Simulator launch retry; ui-2 launch test first + one relaunch.
- [`2026-10-07_ci-pr-critical-path.md`](2026-10-07_ci-pr-critical-path.md)
  — Prepared Flutter cache reuse, balanced complete UI shards, coverage guard.
- [`2026-10-07_failure-concepts-map.md`](2026-10-07_failure-concepts-map.md)
  — Eight failure concepts Present/Soft/Gap map; Feed widget
  `NSFileCoordinator` parity with Share inbox.
- [`2026-10-07_feed-bookmark-consistency.md`](2026-10-07_feed-bookmark-consistency.md)
  — Atomic optimistic writes, queue ordering, newer-intent protection, live sync
  state, and actionable bookmark controls.
- [`2026-10-07_tvos-feed-companion.md`](2026-10-07_tvos-feed-companion.md)
  — tvOS Feed App Group snapshot companion + CI compile proof; watch maps updated.
- [`2026-10-06_ui-trends-low-risk-polish.md`](2026-10-06_ui-trends-low-risk-polish.md)
  — Views/a11y polish mapped to Apr 2026 UI trends; Feed/CI left alone.
- [`2026-10-06_ci-faster-pr-checks.md`](2026-10-06_ci-faster-pr-checks.md)
  — Scope job, build-for-testing + iPhone shards, docs-only routing,
  flutter_bloc_app CI pattern parity.
- [`2026-10-06_ai-native-sdlc-kit.md`](2026-10-06_ai-native-sdlc-kit.md)
  — Tool-agnostic AI-native SDLC kit (intent/spec/plan/REVIEW, skills, gates).
- [`2026-10-06_using-agents-here-sdlc.md`](2026-10-06_using-agents-here-sdlc.md)
  — Human agent entry (New SDLC / Gite themes); cross-links; no product claims.
- [`2026-10-06_feed-bookmark-outbox.md`](2026-10-06_feed-bookmark-outbox.md)
  — Feed bookmark SwiftData outbox + sync engine (OI-08); removes “no mutation
  queue” architecture claim.
- [`2026-10-05_reviewer-facing-polish.md`](2026-10-05_reviewer-facing-polish.md)
  — Custom icon variants, reviewer copy cleanup, public proof map.
- [`2026-10-05_portfolio-reviewer-polish.md`](2026-10-05_portfolio-reviewer-polish.md)
  — Reviewer Feed copy, portfolio intro trim, README honesty table, host-bridge
  idle copy.
- [`2026-10-04_import-leak-scanner-exit.md`](2026-10-04_import-leak-scanner-exit.md)
  — Import-leak guard must fail when the Python scanner exits non-zero
  (process-substitution exit loss).
- [`2026-10-04_session-pattern-check-spm.md`](2026-10-04_session-pattern-check-spm.md)
  — Restore shared-`URLSession` pattern check after #77 removed in-tree
  `AppURLSession.swift`; SPM wording honesty.
- [`2026-10-04_ilkersevim-networking-spm.md`](2026-10-04_ilkersevim-networking-spm.md)
  — Adopt SPM `IlkerSevimNetworking` `1.0.0`; thin app re-export + factory.
- [`2026-10-03_docs-honesty-watchos-ci.md`](2026-10-03_docs-honesty-watchos-ci.md)
  — Portfolio tip pin through #69–#74; CI/checklist proof wording includes
  watchOS (was iPad/Mac-only underclaim).
- [`2026-10-03_mac-unsigned-docs-recipes.md`](2026-10-03_mac-unsigned-docs-recipes.md)
  — Align three standalone Mac `xcodebuild` recipes with #69 unsigned
  compile-proof (`CODE_SIGNING_ALLOWED=NO`, `CODE_SIGN_IDENTITY=-`).
- [`2026-10-03_senior-coding-patterns-map.md`](2026-10-03_senior-coding-patterns-map.md)
  — Stackademic 7 patterns → present/gap/N/A map; feature-flag wording honesty.
- [`2026-10-01_eng-demo-composition-di.md`](2026-10-01_eng-demo-composition-di.md)
  — Inject Engineering demo factories from App composition (Presentation DI).

- [`2026-10-01_uitest-production-risks-honesty.md`](2026-10-01_uitest-production-risks-honesty.md)
  — Production Risks UITest requires seeded push-notifications row (not screen alone).
- [`2026-10-01_macos-watchos-26-7-deployment-floor.md`](2026-10-01_macos-watchos-26-7-deployment-floor.md)
  — macOS / watchOS deployment floors **26.0 → 26.7** (parity with iPhone #63).
- [`2026-10-01_ios-26-7-deployment-floor.md`](2026-10-01_ios-26-7-deployment-floor.md)
  — iPhone / iOS deployment floor **26.7** (`IPHONEOS_DEPLOYMENT_TARGET`); README
  Minimum OS badge; glass availability honesty; tip `cf1aa4d` (#63).
- [`2026-10-01_post63-docs-honesty.md`](2026-10-01_post63-docs-honesty.md)
  — Index #63 change note + portfolio Platform surfaces tip pin through #58–#63.
- [`2026-09-30_amateur-design-polish.md`](2026-09-30_amateur-design-polish.md)
  — DESIGN Liquid Glass prose, README cold-path dedupe, AccentColor token fill.
- [`2026-09-30_local-platform-validation.md`](2026-09-30_local-platform-validation.md)
  — visionOS shared SwiftUI API compile guards (sidebar / glass / OCR init); tip
  `fc2837a` (#57); companion still deferred.
- [`2026-09-29_uitest-idempotent-post-honesty.md`](2026-09-29_uitest-idempotent-post-honesty.md)
  — Idempotent POST UITest Accepted → Simulated duplicate-safe replay; tip
  `db25cfc` (#56).
- [`2026-09-29_uitest-host-bridge-ping-honesty.md`](2026-09-29_uitest-host-bridge-ping-honesty.md)
  — Host bridge ping UITest requires ok:true + demo-1 id (not any text); tip
  `8dd35a5` (#55).
- [`2026-09-29_uitest-feed-retry-honesty.md`](2026-09-29_uitest-feed-retry-honesty.md)
  — Feed Retry UITest must observe loading→failed (no-op tap false-green); tip
  `87455ec` (#53).
- [`2026-09-29_uitest-flutter-host-screen-false-green.md`](2026-09-29_uitest-flutter-host-screen-false-green.md)
  — Flutter demo UITest outcome excludes host screen id (false-green); tip
  `e399339` (#52).
- [`2026-09-29_uitest-launch-progress-retry.md`](2026-09-29_uitest-launch-progress-retry.md)
  — UITest launch-progress relaunch + CI sim reboot retry (no `launchTimeout` on Xcode 27); #51.
- [`2026-09-29_widget-mixed-age-ttl.md`](2026-09-29_widget-mixed-age-ttl.md)
  — Stale widget snapshot uses oldest surviving `cachedAt` for TTL; tip `a7424bc`.
- [`2026-09-29_release-health-score-honesty.md`](2026-09-29_release-health-score-honesty.md)
  — Release health % excludes sample API when live Remote API probe present; tip `6544a31`.
- [`2026-09-29_stale-feed-intent-isolation.md`](2026-09-29_stale-feed-intent-isolation.md)
  — Stale Feed demo must not steal App Intent refresh registration; tip `bc71880`.
- [`2026-09-29_agent-harness-boundaries-evidence.md`](2026-09-29_agent-harness-boundaries-evidence.md)
  — SAFETY-02 costly/credential gates + SAFETY-REPORT evidence / reconstructability.
- [`2026-09-29_uitest-storekit-share-false-green.md`](2026-09-29_uitest-storekit-share-false-green.md)
  — StoreKit / Share inbox UITest false-green harden; tip `c8479a2`.
- [`2026-09-29_cancel-honesty-dashboard.md`](2026-09-29_cancel-honesty-dashboard.md)
  — Dashboard remote-health cancel honesty; tip `3a2569c`.
- [`2026-09-29_uitest-false-green-harden.md`](2026-09-29_uitest-false-green-harden.md)
  — UITest tab / Feed–Items chrome false-green harden; tip `4a39dcb`.
- [`2026-09-28_aasa-live-host-honesty.md`](2026-09-28_aasa-live-host-honesty.md)
  — AASA live-host DNS honesty gate + `superdemo://` cold-path; tip `9aa3e05`.
- [`2026-09-28_portfolio-router-path-honesty.md`](2026-09-28_portfolio-router-path-honesty.md)
  — Portfolio/tour/navigation root-resolvable paths; router path gate; fix
  workspace test paths; tip `6c5d4be`.
- [`2026-09-27_codemap-link-gate-harden.md`](2026-09-27_codemap-link-gate-harden.md)
  — CODEMAP root-resolvable paths; Markdown link-gate `--self-test`; tooling_map
  row; tip `d21d81a`.
- [`2026-09-27_docs-link-honesty.md`](2026-09-27_docs-link-honesty.md)
  — Fix broken DESIGN/change-note hrefs; Markdown relative-link gate; tip
  `1a269e2`.
- [`2026-09-27_ul-host-tip-honesty.md`](2026-09-27_ul-host-tip-honesty.md)
  — Apex Associated Domains host↔entitlement parity + portfolio tip `296211b`.
- [`2026-09-27_aasa-feed-post-honesty.md`](2026-09-27_aasa-feed-post-honesty.md)
  — AASA `/feed/*` + release-note capabilities/shortcuts honesty; AASA path gate.
- [`2026-09-27_next-improvements-e2e.md`](2026-09-27_next-improvements-e2e.md)
  — Docs CI honesty, watch UI smoke, Open Feed Post intent, coverage script,
  widget DerivedData playbook.
- [`2026-09-26_sim-runtime-compat-gate.md`](2026-09-26_sim-runtime-compat-gate.md)
  — Early lint/checklist gate for simctl runtime ↔ device-type 403 class.
- [`2026-09-26_ci-sim-runtime-device-compat.md`](2026-09-26_ci-sim-runtime-device-compat.md)
  — Create CI iPhone from runtime `supportedDeviceTypes` (no 403 on 27.1).
- [`2026-09-26_split-selection-navigation.md`](2026-09-26_split-selection-navigation.md)
  — Feed/Items selection-driven split + Stale Feed nested stack fix.
- [`2026-09-26_watchos-feed-companion.md`](2026-09-26_watchos-feed-companion.md)
  — JP-P2-F watchOS Feed App Group snapshot companion; visionOS deferred.
- [`2026-09-26_p2-harden-edge-cases.md`](2026-09-26_p2-harden-edge-cases.md)
  — Feed snapshot `postCount` / cache-miss clear / Share empty honesty / CI Pro
  sim preference.
- [`2026-09-26_ci-xcode-27.md`](2026-09-26_ci-xcode-27.md)
  — GHA Delivery + release-smoke pin to `xcode-27` / newest released Xcode 27.
- [`2026-09-26_flutter-add-to-app.md`](2026-09-26_flutter-add-to-app.md)
  — JP-P2-D Flutter module embed + MethodChannel `feed.cacheStatus`.
- [`2026-09-26_share-extension-inbox.md`](2026-09-26_share-extension-inbox.md)
  — JP-P2-A Share extension App Group inbox + Engineering demo.
- [`2026-09-26_readme-lean-badges.md`](2026-09-26_readme-lean-badges.md)
  — Lean README badge rows + docs links (no license/coverage theater).
- [`2026-09-25_storekit-product-query-demo.md`](2026-09-25_storekit-product-query-demo.md)
  — JP-P1-D StoreKit 2 product query Engineering demo (config file; no purchase).
- [`2026-09-25_performance-lab-widget-concurrency.md`](2026-09-25_performance-lab-widget-concurrency.md)
  — JP-P1-E performance lab: widget App Group recipe + concurrency talk track;
  Live Activity pending JP-P1-A.
- [`2026-09-25_local-notification-demo.md`](2026-09-25_local-notification-demo.md)
  — JP-P1-C local stale-Feed reminder demo (not APNs).
- [`2026-09-25_refresh-feed-app-intent.md`](2026-09-25_refresh-feed-app-intent.md)
  — JP-P1-B parameterized Refresh Feed App Intent + typed `feedRefreshRequestID`.
- [`2026-09-25_checklist_gate.md`](2026-09-25_checklist_gate.md)
  — Delivery checklist gate + Flutter-named bin/tooling parity (`tooling_map.md`).
- [`2026-09-25_native-host-bridge.md`](2026-09-25_native-host-bridge.md)
  — JP-P0-C native host-bridge contract (`feed.cacheStatus`) + Engineering demo.
- [`2026-09-25_widgetkit-feed-snapshot.md`](2026-09-25_widgetkit-feed-snapshot.md)
  — JP-P0-B WidgetKit Feed App Group snapshot + iOS-only extension embed.
- [`2026-09-25_platform-skill-map.md`](2026-09-25_platform-skill-map.md)
  — JP-P0-A platform surfaces inventory on portfolio map (honest not-in-repo rows).
- [`2026-09-25_code-quality-overview.md`](2026-09-25_code-quality-overview.md)
  — FP-P1-D code quality overview + coverage honesty (no fake `%` badge).
- [`2026-09-25_agent-worktree-maintain.md`](2026-09-25_agent-worktree-maintain.md)
  — FP-P1-C agent-worktree + thin agent-maintain; FP-P1-B harness scorecard +
  SAFETY-REPORT template.
- [`2026-09-25_feature-modularity-guards.md`](2026-09-25_feature-modularity-guards.md)
  — FP-P1-A feature folder contract + cross-feature import leak checks in lint.
- [`2026-09-25_engineering-quality-scorecard.md`](2026-09-25_engineering-quality-scorecard.md)
  — FP-P0-B Engineering scorecard (min-of-areas) + honest gate + README badge.
- [`2026-09-25_adr-bootstrap.md`](2026-09-25_adr-bootstrap.md)
  — FP-P0-D ADR index (layering, offline, crash deferral, Sonar skip, CI honesty).
- [`2026-09-25_codemap_architecture_tour.md`](2026-09-25_codemap_architecture_tour.md)
  — Root CODEMAP + ≤15-min architecture tour + lean README/AGENTS links (FP-P0-A).
- [`2026-09-25_offline-invariants-matrix.md`](2026-09-25_offline-invariants-matrix.md)
  — FP-P0-C named offline invariants (OI-01…OI-07) + link from offline-first.
- [`2026-09-15_agent-docs-bloc-patterns.md`](2026-09-15_agent-docs-bloc-patterns.md)
  — Minimal `docs/ai/` routing + safety contracts from bloc_test_app patterns.
- [`2026-09-15_swiftdata-store-recovery.md`](2026-09-15_swiftdata-store-recovery.md)
  — ModelContainer wipe + recreate before in-memory fallback.
- [`2026-09-15_mainactor-isolation-layer-check.md`](2026-09-15_mainactor-isolation-layer-check.md)
  — MainActor `nonisolated` constants + layer-check `rg`/`grep` fallback.
- [`2026-09-15_app-intents-open-destinations.md`](2026-09-15_app-intents-open-destinations.md)
  — App Intents + Shortcuts for Open Feed / Items / Production Risks.
- [`2026-09-15_signposts-cache-ttl.md`](2026-09-15_signposts-cache-ttl.md)
  — OSSignposter on Feed/UIKit + optional Feed cache TTL.
- [`2026-09-15_associated-domains.md`](2026-09-15_associated-domains.md)
  — Associated Domains entitlement + HTTPS universal-link path parsing.
- [`2026-09-15_keychain-token-demo.md`](2026-09-15_keychain-token-demo.md)
  — Flag-gated Keychain token refresher + AccessTokenStore; CI-safe Liquid Glass trim.
- [`2026-09-15_liquid-glass-chrome.md`](2026-09-15_liquid-glass-chrome.md)
  — Tab API + chrome-only Liquid Glass helpers (toolbars / empty actions).
- [`2026-09-15_swiftformat-version-pin.md`](2026-09-15_swiftformat-version-pin.md)
  — Pin SwiftFormat **0.63.0** in lint/format gates; CI-green audit note.
- [`2026-09-15_feed-items-diagnostics-hardening.md`](2026-09-15_feed-items-diagnostics-hardening.md)
  — Cancel-safe refresh, stale feed cache UI, deep links, OSLog crash monitor,
  ModelContainer recovery; docs aligned to Xcode 27 / Swift 6.4 (CI picks newest
  released Xcode on `macos-26`).
- [`2026-05-19_ui-test-ci-stability.md`](2026-05-19_ui-test-ci-stability.md)
  — UI test terminate between launches, Feed sample repo under `-UITesting`, CI fix.
- [`2026-05-18_fastlane-ci-wrapper-hardening.md`](2026-05-18_fastlane-ci-wrapper-hardening.md)
  — Fastlane env isolation, generated-output cleanup, and wrapper docs.
- [`2026-05-18_ci-parallel-lanes.md`](2026-05-18_ci-parallel-lanes.md)
  — GitHub Actions lint/test/platform proof split into parallel lanes with
  `lint-build-test` preserved as aggregate gate.
- [`2026-05-16_feed-feature-shipped.md`](2026-05-16_feed-feature-shipped.md)
  — Feed tab, layered module, SwiftData cache, tests, doc sync.
- [`2026-05-16_portfolio-documentation-and-feed-roadmap.md`](2026-05-16_portfolio-documentation-and-feed-roadmap.md)
  — Portfolio reviewer docs (pre-Feed Swift); follow-up completed in shipped note above.
- See also dated files in this folder (`2026-05-15_*.md`).

Use this for:

- migration notes,
- cross-cutting behavior changes,
- bug-fix summaries with proof,
- decisions too small for a full plan.
