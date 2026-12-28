//
//  superDemoAppUITests.swift
//  superDemoAppUITests
//
//  Created by İlker Sevim on 15.05.2026.
//

import XCTest

final class superDemoAppUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    @MainActor
    override func tearDown() {
        UiTestSupport.terminateApplication(XCUIApplication())
        super.tearDown()
    }

    @MainActor
    func testLaunchShowsAddItemControl() {
        for attempt in 1 ... 2 {
            let app = UiTestSupport.launchApplication(from: self)
            UiTestSupport.openItemsTab(in: app)
            if UiTestSupport.waitForItemsChrome(in: app) {
                return
            }
            UiTestSupport.terminateApplication(app)
            if attempt < 2 {
                RunLoop.current.run(until: Date().addingTimeInterval(2))
            }
        }
        XCTFail("Items tab chrome did not appear after 2 launch attempts")
    }

    @MainActor
    func testDashboardShowsProductionRisks() {
        let app = UiTestSupport.launchApplication(from: self)

        // Same dashboard scroll path as Engineering demos — `app.buttons[...]` +
        // unscrolled `scrollToElement` missed the CollectionView link on CI.
        UiTestSupport.openEngineeringDemo(
            linkIdentifier: "productionRisksLink",
            screenIdentifier: "productionRisksScreen",
            in: app
        )

        // Screen id alone false-greens an empty risks list. Seeded sample risks
        // always include `push-notifications` — require that row + title/mitigation.
        let pushRow = app.descendants(matching: .any)
            .matching(identifier: "productionRiskRow-push-notifications")
            .firstMatch
        XCTAssertTrue(
            pushRow.waitForExistence(timeout: 10),
            "Missing seeded productionRiskRow-push-notifications"
        )
        let label = pushRow.label
        XCTAssertTrue(
            label.contains("Push Notifications"),
            "Push risk row title missing from accessibility label: \(label)"
        )
        XCTAssertTrue(
            label.localizedCaseInsensitiveContains("Mitigation")
                || label.localizedCaseInsensitiveContains("APNs")
                || label.localizedCaseInsensitiveContains("TestFlight"),
            "Push risk mitigation/detail missing from accessibility label: \(label)"
        )
    }

    @MainActor
    func testDeepLinkOpensFeedTab() {
        let app = UiTestSupport.launchApplication(from: self, deepLinkURL: "superdemo://feed")
        XCTAssertTrue(UiTestSupport.waitForFeedChrome(in: app))
    }

    @MainActor
    func testDeepLinkOpensItemsTab() {
        // TabView can leave Dashboard selected briefly on slow CI sims (ui-1 run 48797781664).
        for attempt in 1 ... 2 {
            let app = UiTestSupport.launchApplication(from: self, deepLinkURL: "superdemo://items")
            if UiTestSupport.waitForItemsChrome(in: app, timeout: 30) {
                return
            }
            if attempt == 2 {
                func present(_ identifier: String) -> Bool {
                    app.descendants(matching: .any)
                        .matching(identifier: identifier)
                        .firstMatch
                        .waitForExistence(timeout: 1)
                }
                XCTFail(
                    "Items chrome did not open from superdemo://items"
                        + " dashboard=\(present("productionReadinessDashboard"))"
                        + " list=\(present("itemsList"))"
                        + " loading=\(present("itemsLoading"))"
                        + " detail=\(present("itemDetail"))"
                )
                return
            }
            UiTestSupport.terminateApplication(app)
            RunLoop.current.run(until: Date().addingTimeInterval(2))
        }
    }

    @MainActor
    func testDeepLinkOpensFeedPostDetail() {
        // One launch with `-UITestOpenURL`. `XCUIApplication.open` relaunches
        // and, on CI ui-1 run 37773620216, the following launch reported
        // “does not have a process ID” after the StoreKit demo. Compact split
        // may show only the detail column — wait for that identifier.
        let app = UiTestSupport.launchApplication(from: self, deepLinkURL: "superdemo://feed/1")
        let detail = app.descendants(matching: .any).matching(identifier: "feedPostDetail-1").firstMatch
        guard detail.waitForExistence(timeout: 30) else {
            func present(_ identifier: String) -> Bool {
                app.descendants(matching: .any)
                    .matching(identifier: identifier)
                    .firstMatch
                    .waitForExistence(timeout: 1)
            }
            XCTFail(
                "Feed post detail did not open from superdemo://feed/1"
                    + " row=\(present("feedPostRow-1"))"
                    + " list=\(present("feedList"))"
                    + " loading=\(present("feedLoading"))"
                    + " dashboard=\(present("productionReadinessDashboard"))"
                    + " items=\(present("itemsList"))"
            )
            return
        }
    }

    @MainActor
    func testUIKitShowcaseCollectionIsReachable() {
        let app = UiTestSupport.launchApplication(from: self)

        // Same dashboard scroll path as Engineering demos — `app.buttons[...]` +
        // unscrolled `scrollToElement` missed `uikitShowcaseLink` once the demos
        // list grew (watch/tvOS companions) and SwiftUI stopped exposing the
        // NavigationLink as a top-level Button.
        UiTestSupport.openEngineeringDemo(
            linkIdentifier: "uikitShowcaseLink",
            screenIdentifier: "uikitShowcaseCollection",
            in: app
        )

        let collection = app.collectionViews["uikitShowcaseCollection"]
        XCTAssertTrue(collection.waitForExistence(timeout: 10))

        let firstCell = collection.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
        firstCell.tap()
        let detail = app.descendants(matching: .any)
            .matching(identifier: "uikitModuleDetail")
            .firstMatch
        XCTAssertTrue(detail.waitForExistence(timeout: 10))
    }

    @MainActor
    func testFeedTabIsReachable() {
        let app = UiTestSupport.launchApplication(from: self)

        UiTestSupport.openFeedTab(in: app)
        XCTAssertTrue(UiTestSupport.waitForFeedChrome(in: app))
    }

    @MainActor
    func testFeedPostRowOpensDetail() {
        let app = UiTestSupport.launchApplication(from: self)

        UiTestSupport.openFeedTab(in: app)
        XCTAssertTrue(UiTestSupport.waitForFeedChrome(in: app))

        let postRow = app.descendants(matching: .any).matching(identifier: "feedPostRow-1").firstMatch
        XCTAssertTrue(postRow.waitForExistence(timeout: 10))
        postRow.tap()

        let detail = app.descendants(matching: .any).matching(identifier: "feedPostDetail-1").firstMatch
        XCTAssertTrue(detail.waitForExistence(timeout: 10), "Feed post detail did not open from list selection")
    }

    /// Offline bookmark outbox: toggle queues locally and shows pending chrome.
    @MainActor
    func testOfflineBookmarkToggleShowsPending() {
        let app = UiTestSupport.launchApplication(
            from: self,
            extraArguments: ["-OfflineBookmarkDemo"]
        )
        UiTestSupport.openFeedTab(in: app)
        XCTAssertTrue(UiTestSupport.waitForFeedChrome(in: app))

        let bookmark = app.descendants(matching: .any).matching(identifier: "feedBookmark-1").firstMatch
        XCTAssertTrue(bookmark.waitForExistence(timeout: 10))
        bookmark.tap()

        let pending = app.descendants(matching: .any)
            .matching(identifier: "feedBookmarkPending-1")
            .firstMatch
        XCTAssertTrue(
            pending.waitForExistence(timeout: 10),
            "Offline bookmark toggle should show pending sync indicator"
        )
    }

    /// Selection-driven Feed/Items smoke on the hosted iPhone destination.
    /// Hosted iPad/Mac lanes are **build-only** — see `docs/testing.md` (adaptive shell note).
    @MainActor
    func testItemRowOpensDetail() {
        // One soft relaunch — shard runners can leave Accessibility snapshots wedged
        // after several Engineering demos (CI: Timed out while evaluating UI query).
        for attempt in 1 ... 2 {
            let app = UiTestSupport.launchApplication(from: self, extraArguments: ["-ReviewerDemoMode"])

            UiTestSupport.openItemsTab(in: app)
            guard UiTestSupport.waitForItemsChrome(in: app, timeout: 20) else {
                app.terminate()
                if attempt == 2 {
                    XCTFail("Items chrome missing after reviewer seed")
                }
                continue
            }
            guard UiTestSupport.waitForItemsLoadSettled(in: app, timeout: 20) else {
                app.terminate()
                if attempt == 2 {
                    XCTFail("Items load did not settle after reviewer seed")
                }
                continue
            }

            let list = app.descendants(matching: .any).matching(identifier: "itemsList").firstMatch
            guard list.waitForExistence(timeout: 12) else {
                app.terminate()
                if attempt == 2 {
                    XCTFail("Items list missing after reviewer seed")
                }
                continue
            }

            let row = app.descendants(matching: .any)
                .matching(NSPredicate(format: "identifier BEGINSWITH %@", "itemRow-"))
                .firstMatch
            guard row.waitForExistence(timeout: 10) else {
                app.terminate()
                if attempt == 2 {
                    XCTFail("Seeded item row missing")
                }
                continue
            }
            row.tap()

            let detail = app.descendants(matching: .any).matching(identifier: "itemDetail").firstMatch
            if detail.waitForExistence(timeout: 10) {
                return
            }
            app.terminate()
            if attempt == 2 {
                XCTFail("Item detail did not open from list selection")
            }
        }
    }

    @MainActor
    func testFeedAccessibilityChromeRowsAndRetry() {
        let app = UiTestSupport.launchApplication(from: self)

        UiTestSupport.openFeedTab(in: app)
        XCTAssertTrue(UiTestSupport.waitForFeedChrome(in: app))

        let refreshButton = app.buttons.matching(identifier: "refreshFeed").firstMatch
        let refresh = refreshButton.waitForExistence(timeout: 10)
            ? refreshButton
            : app.descendants(matching: .any).matching(identifier: "refreshFeed").firstMatch
        XCTAssertTrue(refresh.waitForExistence(timeout: 10))
        XCTAssertEqual(refresh.label, "Refresh Feed")

        let postRow = app.descendants(matching: .any).matching(identifier: "feedPostRow-1").firstMatch
        XCTAssertTrue(postRow.waitForExistence(timeout: 10))
        XCTAssertEqual(
            postRow.label,
            "Architecture snapshot. Deterministic Feed row for reviewer mode, UI tests, and simulator walks."
        )

        app.terminate()
        let failingApp = UiTestSupport.launchApplication(from: self, extraArguments: ["-UITestingFeedFailure"])
        UiTestSupport.openFeedTab(in: failingApp)
        XCTAssertTrue(failingApp.staticTexts["Could Not Load Feed"].waitForExistence(timeout: 10))
        XCTAssertTrue(
            UiTestSupport.waitForAnyIdentifier(["feedFailed-1"], in: failingApp, timeout: 10),
            "Initial feed failure missing attempt-1 outcome chrome"
        )

        let retry = failingApp.buttons["feedRetry"].firstMatch
        XCTAssertTrue(retry.waitForExistence(timeout: 10))
        XCTAssertEqual(retry.label, "Retry")
        retry.tap()
        // Must advance completedRefreshCount — Retry-still-exists alone was a no-op pass.
        XCTAssertTrue(
            UiTestSupport.waitForAnyIdentifier(
                ["feedFailed-2", "feedLoading"],
                in: failingApp,
                timeout: 15
            ),
            "Retry tap did not start a new feed refresh cycle"
        )
        XCTAssertTrue(
            UiTestSupport.waitForAnyIdentifier(["feedFailed-2"], in: failingApp, timeout: 15),
            "Retry tap did not return to failed outcome for attempt 2"
        )
        XCTAssertTrue(failingApp.buttons["feedRetry"].firstMatch.waitForExistence(timeout: 10))
    }

    @MainActor
    func testStaleFeedFixtureShowsBannerOnFeedTab() {
        let app = UiTestSupport.launchApplication(from: self, extraArguments: ["-StaleFeedDemo"])
        UiTestSupport.openFeedTab(in: app)
        XCTAssertTrue(UiTestSupport.waitForFeedChrome(in: app))

        let banner = app.descendants(matching: .any).matching(identifier: "feedStaleBanner").firstMatch
        XCTAssertTrue(banner.waitForExistence(timeout: 10))

        let postRow = app.descendants(matching: .any).matching(identifier: "feedPostRow-1").firstMatch
        XCTAssertTrue(postRow.waitForExistence(timeout: 10))
    }

    @MainActor
    func testStaleFeedEngineeringDemoShowsBanner() {
        let app = UiTestSupport.launchApplication(from: self)
        UiTestSupport.openEngineeringDemo(
            linkIdentifier: "staleFeedDemoLink",
            screenIdentifier: "staleFeedDemoScreen",
            in: app
        )

        let banner = app.descendants(matching: .any).matching(identifier: "feedStaleBanner").firstMatch
        XCTAssertTrue(banner.waitForExistence(timeout: 15))
    }

    @MainActor
    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            let app = XCUIApplication()
            app.launchArguments.append("-UITesting")
            app.launch()
        }
    }
}
