//
//  UiTestSupport.swift
//  superDemoAppUITests
//

import XCTest

enum UiTestSupport {
    private static let terminateTimeout: TimeInterval = 20
    private static let foregroundTimeout: TimeInterval = 30

    /// Ends a running app instance so the next `launch()` does not hang on XCTest terminate (common on CI).
    @MainActor
    static func terminateApplication(_ app: XCUIApplication) {
        guard app.state != .notRunning else { return }

        app.terminate()
        _ = app.wait(for: .notRunning, timeout: self.terminateTimeout)
    }

    /// Launches the app with flags that disable live network in UI-test builds.
    ///
    /// Pass `from:` so launch-progress XCTFails (`continueAfterFailure`) can
    /// terminate + retry once — needed when Simulator wedges mid-suite.
    ///
    /// Note: `XCUIApplication.launchTimeout` is unavailable on CI Xcode 27
    /// (compile error on run 36585758371). Cap relies on foreground wait +
    /// one relaunch here, and `bin/ci-iphone-test.sh` sim-reboot retry on
    /// “Timed out while requesting launch progress”.
    @MainActor
    static func launchApplication(
        from testCase: XCTestCase? = nil,
        extraArguments: [String] = [],
        deepLinkURL: String? = nil
    ) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-UITesting",
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US",
        ] + extraArguments
        if let deepLinkURL {
            // Must match `AppLaunchConfiguration.uiTestOpenURLArgument`.
            // The UI-test target does not import the app module.
            arguments.append(contentsOf: ["-UITestOpenURL", deepLinkURL])
        }
        app.launchArguments = arguments

        let previousContinue = testCase?.continueAfterFailure
        if let testCase {
            testCase.continueAfterFailure = true
        }
        defer {
            if let testCase, let previousContinue {
                testCase.continueAfterFailure = previousContinue
            }
        }

        let attempts = testCase == nil ? 1 : 2
        for attempt in 1 ... attempts {
            self.terminateApplication(app)
            app.launch()
            if app.wait(for: .runningForeground, timeout: self.foregroundTimeout) {
                return app
            }
            self.terminateApplication(app)
            if attempt < attempts {
                RunLoop.current.run(until: Date().addingTimeInterval(2))
            }
        }

        XCTFail("App did not reach runningForeground after \(attempts) launch attempt(s)")
        return app
    }

    /// Opens the Dashboard tab across iPhone bottom tabs and iPad top/sidebar tabs.
    @MainActor
    static func openDashboardTab(in app: XCUIApplication) {
        self.openTab(
            titled: "Dashboard",
            accessibilityIdentifier: "dashboardTab",
            alternateTitles: ["Kontrol Paneli"],
            in: app
        )
    }

    /// Opens an Engineering demos `NavigationLink` from the Production Readiness dashboard.
    @MainActor
    static func openEngineeringDemo(
        linkIdentifier: String,
        screenIdentifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval = 20
    ) {
        self.openDashboardTab(in: app)
        let dashboard = self.waitForListOrCollection(
            identifier: "productionReadinessDashboard",
            in: app,
            timeout: max(timeout, 30)
        )
        self.waitForProductionReadinessLoadingToClear(in: app, timeout: max(timeout, 35))

        // Reset to top so mid/lower links (Feed widget … watch) are reached by
        // downward scroll even when a prior demo left the list mid-way.
        self.scrollToTop(on: dashboard)
        self.scrollToDashboardLink(
            identifier: linkIdentifier,
            in: app,
            within: dashboard,
            timeout: max(timeout, 55),
            maxSwipes: 55
        )

        var demoLink = self.waitForDashboardLink(
            identifier: linkIdentifier,
            in: dashboard,
            timeout: max(timeout, 18)
        )
        if demoLink == nil {
            self.scrollToTop(on: dashboard)
            self.scrollToDashboardLink(
                identifier: linkIdentifier,
                in: app,
                within: dashboard,
                timeout: 20,
                maxSwipes: 20
            )
            demoLink = self.waitForDashboardLink(
                identifier: linkIdentifier,
                in: dashboard,
                timeout: 10
            )
        }
        guard let demoLink else {
            XCTFail("Missing demo link \(linkIdentifier)")
            return
        }

        var tappableLink = demoLink
        if !tappableLink.isHittable {
            self.scrollToDashboardLink(
                identifier: linkIdentifier,
                in: app,
                within: dashboard,
                timeout: 18,
                maxSwipes: 18
            )
            if let refreshed = self.waitForDashboardLink(
                identifier: linkIdentifier,
                in: dashboard,
                timeout: 8
            ) {
                tappableLink = refreshed
            }
        }
        XCTAssertTrue(tappableLink.isHittable, "Demo link \(linkIdentifier) exists but is not hittable")
        tappableLink.tap()

        XCTAssertTrue(
            self.waitForDemoScreen(
                identifier: screenIdentifier,
                in: app,
                timeout: max(timeout, 30)
            ),
            "Missing demo screen \(screenIdentifier)"
        )
    }

    /// True when any descendant matches `identifier` within `timeout`.
    ///
    /// Prefers typed queries (`staticTexts` / `buttons`) before `descendants(.any)`
    /// so Flutter / large trees do not stall each poll.
    @MainActor
    static func waitForAnyIdentifier(
        _ identifiers: [String],
        in app: XCUIApplication,
        timeout: TimeInterval = 15
    ) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let found = identifiers.contains { identifier in
                if app.staticTexts.matching(identifier: identifier).firstMatch.exists {
                    return true
                }
                if app.buttons.matching(identifier: identifier).firstMatch.exists {
                    return true
                }
                if app.otherElements.matching(identifier: identifier).firstMatch.exists {
                    return true
                }
                return app.descendants(matching: .any).matching(identifier: identifier).firstMatch.exists
            }
            if found {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        return false
    }

    /// True when any descendant identifier has the given prefix (e.g. `visionLine_`).
    ///
    /// Polls typed element queries first. Avoids a single long
    /// `descendants(.any).waitForExistence` — on Xcode 27.2 CI that path can
    /// hang with “Timed out while evaluating UI query” (StoreKit ui-1,
    /// Delivery run 42860011085) without weakening the terminal-state assert.
    @MainActor
    static func waitForIdentifierPrefix(
        _ prefix: String,
        in app: XCUIApplication,
        timeout: TimeInterval = 15
    ) -> Bool {
        let predicate = NSPredicate(format: "identifier BEGINSWITH %@", prefix)
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if app.cells.matching(predicate).firstMatch.exists {
                return true
            }
            if app.staticTexts.matching(predicate).firstMatch.exists {
                return true
            }
            if app.otherElements.matching(predicate).firstMatch.exists {
                return true
            }
            if app.buttons.matching(predicate).firstMatch.exists {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.25))
        }
        return false
    }

    /// Opens the Feed tab when the root shell uses `TabView`.
    @MainActor
    static func openFeedTab(in app: XCUIApplication) {
        self.openTab(
            titled: "Feed",
            accessibilityIdentifier: "feedTab",
            alternateTitles: ["Akış"],
            in: app
        )
    }

    /// Waits for Feed chrome (toolbar, states, list, row, or post detail).
    /// Compact `NavigationSplitView` may show only the detail column after
    /// `superdemo://feed/<id>` selection — treat `feedPostDetail-*` as Feed UI.
    /// `isSelected` on tab buttons is unreliable on CI.
    /// Does **not** accept bare `app.cells.firstMatch` — Dashboard/Items also have
    /// cells, which previously false-greened Feed tab / deep-link smoke.
    @MainActor
    static func waitForFeedChrome(in app: XCUIApplication, timeout: TimeInterval = 30) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        let detailPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "feedPostDetail-")
        let rowPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "feedPostRow-")
        let failedPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "feedFailed-")
        while Date() < deadline {
            let refresh = app.buttons["refreshFeed"]
            let refreshToolbar = app.toolbars.buttons["refreshFeed"]
            let refreshEmpty = app.buttons["refreshFeedEmpty"]
            let refreshLabel = app.buttons["Refresh Feed"]
            let retry = app.buttons["feedRetry"]
            let feedFailed = app.descendants(matching: .any).matching(failedPredicate).firstMatch
            let feedFailedLabel = app.staticTexts["Could Not Load Feed"]
            let feedLoading = app.descendants(matching: .any).matching(identifier: "feedLoading").firstMatch
            let feedEmptyChrome = app.descendants(matching: .any).matching(identifier: "feedEmpty").firstMatch
            let feedEmpty = app.staticTexts["No Posts"]
            let feedList = app.descendants(matching: .any).matching(identifier: "feedList").firstMatch
            let feedPostRow = app.descendants(matching: .any).matching(rowPredicate).firstMatch
            let feedPostDetail = app.descendants(matching: .any).matching(detailPredicate).firstMatch
            let staleBanner = app.descendants(matching: .any).matching(identifier: "feedStaleBanner").firstMatch

            let hasFeedUI =
                refresh.exists
                    || refreshToolbar.exists
                    || refreshEmpty.exists
                    || refreshLabel.exists
                    || retry.exists
                    || feedFailed.exists
                    || feedFailedLabel.exists
                    || feedLoading.exists
                    || feedEmptyChrome.exists
                    || feedEmpty.exists
                    || feedList.exists
                    || feedPostRow.exists
                    || feedPostDetail.exists
                    || staleBanner.exists
            if hasFeedUI {
                return true
            }

            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        return false
    }

    /// Opens the Items tab when the root shell uses `TabView`.
    @MainActor
    static func openItemsTab(in app: XCUIApplication) {
        self.openTab(
            titled: "Items",
            accessibilityIdentifier: "itemsTab",
            alternateTitles: ["Öğeler"],
            in: app
        )
    }

    /// Resolves tabs on iPhone (`tabBars`) and iPad (top bar / sidebar), avoiding ambiguous multi-match taps.
    /// Fails the test when no tab control can be tapped — never silently no-ops.
    @MainActor
    private static func openTab(
        titled title: String,
        accessibilityIdentifier: String,
        alternateTitles: [String] = [],
        in app: XCUIApplication
    ) {
        if self.tapTabBarButton(
            matchingIdentifier: accessibilityIdentifier,
            in: app,
            timeout: 2
        ) {
            return
        }

        let titles = [title] + alternateTitles
        for (index, tabTitle) in titles.enumerated() {
            let wait: TimeInterval = index == 0 ? 3 : 2
            if self.tapTabBarButton(labeled: tabTitle, in: app, timeout: wait) {
                return
            }
        }

        // iPadOS 18+ often exposes tabs outside `tabBars` (top bar / sidebar).
        for (index, tabTitle) in titles.enumerated() {
            let wait: TimeInterval = index == 0 ? 3 : 2
            let titledQuery = app.buttons.matching(NSPredicate(format: "label == %@", tabTitle))
            if titledQuery.firstMatch.waitForExistence(timeout: wait) {
                let titledCount = titledQuery.count
                for elementIndex in 0 ..< titledCount {
                    let element = titledQuery.element(boundBy: elementIndex)
                    if element.exists, element.isHittable {
                        element.tap()
                        return
                    }
                }
            }
        }

        self.tapFirstHittable(matching: accessibilityIdentifier, in: app, timeout: 5)
    }

    @MainActor
    @discardableResult
    private static func tapTabBarButton(
        matchingIdentifier identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval
    ) -> Bool {
        let tabBarMatch = app.tabBars.buttons.matching(identifier: identifier).firstMatch
        if tabBarMatch.waitForExistence(timeout: timeout), tabBarMatch.exists {
            if !tabBarMatch.isSelected {
                tabBarMatch.tap()
            }
            return true
        }
        let anyMatch = app.descendants(matching: .any).matching(identifier: identifier).firstMatch
        guard anyMatch.waitForExistence(timeout: min(timeout, 1.5)), anyMatch.exists else {
            return false
        }
        if !anyMatch.isSelected {
            anyMatch.tap()
        }
        return true
    }

    @MainActor
    @discardableResult
    private static func tapTabBarButton(
        labeled title: String,
        in app: XCUIApplication,
        timeout: TimeInterval
    ) -> Bool {
        let tabBarButton = app.tabBars.buttons[title]
        guard tabBarButton.waitForExistence(timeout: timeout), tabBarButton.exists else {
            return false
        }
        if !tabBarButton.isSelected {
            tabBarButton.tap()
        }
        return true
    }

    /// Taps the first hittable match for an accessibility id (iPad can expose duplicate tab nodes).
    /// Missing or non-hittable ids fail the test — silent return caused false greens on wrong tabs.
    @MainActor
    private static func tapFirstHittable(
        matching identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval
    ) {
        let query = app.descendants(matching: .any).matching(identifier: identifier)
        guard query.firstMatch.waitForExistence(timeout: timeout) else {
            XCTFail("Tab control \(identifier) did not appear within \(timeout)s")
            return
        }

        let count = query.count
        if count > 0 {
            for index in 0 ..< count {
                let element = query.element(boundBy: index)
                if element.exists, element.isHittable {
                    element.tap()
                    return
                }
            }
        }

        let fallback = query.firstMatch
        guard fallback.exists else {
            XCTFail("Tab control \(identifier) vanished before tap")
            return
        }
        // Last resort: XCTest may still accept tap when isHittable is flaky on CI.
        fallback.tap()
    }

    /// Waits for Items chrome (toolbar, empty-state action, list, row, or error).
    /// Does **not** accept bare `app.cells.firstMatch` — other tabs also have cells.
    ///
    /// Uses short `waitForExistence` slices instead of bare `.exists` — on CI,
    /// unbounded accessibility snapshot evaluation of toolbar `addItem` has hung
    /// for minutes (`Timed out while evaluating UI query` in `testItemRowOpensDetail`).
    @MainActor
    static func waitForItemsChrome(in app: XCUIApplication, timeout: TimeInterval = 30) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        let rowPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "itemRow-")
        let identifiers = [
            "itemsList",
            "itemDetail",
            "itemsEmpty",
            "itemsFailed",
            "itemsLoading",
            "addItem",
            "addItemEmpty",
        ]
        while Date() < deadline {
            let slice = min(0.8, max(0.2, deadline.timeIntervalSinceNow))
            // Typed queries first — full-tree walks are slow on CI between ui-1 cases.
            if app.tables["itemsList"].waitForExistence(timeout: slice) {
                return true
            }
            if Date() >= deadline {
                return false
            }
            if app.staticTexts["No Items"].waitForExistence(timeout: min(slice, 0.35)) {
                return true
            }
            if app.staticTexts["Could Not Load Items"].waitForExistence(timeout: min(slice, 0.35)) {
                return true
            }
            // Prefer feature-body IDs before toolbar add — fewer hanging snapshots.
            for identifier in identifiers {
                let match = app.descendants(matching: .any)
                    .matching(identifier: identifier)
                    .firstMatch
                if match.waitForExistence(timeout: slice) {
                    return true
                }
                if Date() >= deadline {
                    return false
                }
            }
            let itemRow = app.descendants(matching: .any)
                .matching(rowPredicate)
                .firstMatch
            if itemRow.waitForExistence(timeout: slice) {
                return true
            }
        }
        return false
    }

    /// Waits until Items leave the first-load placeholder (or show list/empty/failed).
    @MainActor
    static func waitForItemsLoadSettled(in app: XCUIApplication, timeout: TimeInterval = 20) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        let rowPredicate = NSPredicate(format: "identifier BEGINSWITH %@", "itemRow-")
        while Date() < deadline {
            let slice = min(0.8, max(0.2, deadline.timeIntervalSinceNow))
            let settledIDs = ["itemsList", "itemsEmpty", "itemsFailed", "itemDetail", "addItemEmpty"]
            for identifier in settledIDs {
                let match = app.descendants(matching: .any)
                    .matching(identifier: identifier)
                    .firstMatch
                if match.waitForExistence(timeout: slice) {
                    return true
                }
                if Date() >= deadline {
                    return false
                }
            }
            let itemRow = app.descendants(matching: .any)
                .matching(rowPredicate)
                .firstMatch
            if itemRow.waitForExistence(timeout: slice) {
                return true
            }
            // Still on skeleton — keep polling until timeout.
            let loading = app.descendants(matching: .any)
                .matching(identifier: "itemsLoading")
                .firstMatch
            _ = loading.waitForExistence(timeout: 0.2)
        }
        return false
    }

    /// SwiftUI `List` surfaces as a table on iOS; collection view on some SDKs.
    @MainActor
    @discardableResult
    static func waitForListOrCollection(
        identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval = 10
    ) -> XCUIElement {
        let table = app.tables[identifier]
        if table.waitForExistence(timeout: timeout) {
            return table
        }
        let collection = app.collectionViews[identifier]
        XCTAssertTrue(collection.waitForExistence(timeout: timeout))
        return collection
    }

    /// Waits for the dashboard skeleton only while `productionReadinessLoading` shows.
    /// Engineering demo links may stay off-screen in virtualized lists until scroll —
    /// do not block on link identifiers here (ui-2 `uikitShowcaseLink`, ui-3 risks).
    @MainActor
    private static func waitForProductionReadinessLoadingToClear(
        in app: XCUIApplication,
        timeout: TimeInterval
    ) {
        let loading = app.descendants(matching: .any)
            .matching(identifier: "productionReadinessLoading")
            .firstMatch
        guard loading.waitForExistence(timeout: 0.75) else {
            return
        }

        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let slice = min(0.35, max(0.12, deadline.timeIntervalSinceNow))
            if !loading.waitForExistence(timeout: slice) {
                return
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.12))
        }
    }

    /// Polls for an Engineering demo `NavigationLink` using typed queries first.
    /// Avoids repeated `descendants(matching: .any).exists` during scroll — that
    /// path can take seconds per swipe on Xcode 27 CI and never reach lower links
    /// (`watchCompanionDemoLink`, ui-4 run 48836585781).
    @MainActor
    private static func waitForDashboardLink(
        identifier: String,
        in dashboard: XCUIElement,
        timeout: TimeInterval
    ) -> XCUIElement? {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let slice = min(0.35, max(0.12, deadline.timeIntervalSinceNow))
            if let link = self.resolveDashboardLink(
                identifier: identifier,
                in: dashboard,
                pollSlice: slice
            ) {
                return link
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return nil
    }

    @MainActor
    @discardableResult
    private static func scrollToDashboardLink(
        identifier: String,
        in app: XCUIApplication,
        within dashboard: XCUIElement,
        timeout: TimeInterval,
        maxSwipes: Int
    ) -> XCUIElement? {
        let deadline = Date().addingTimeInterval(timeout)
        var remainingSwipes = maxSwipes
        let scroller = dashboard.waitForExistence(timeout: 1) ? dashboard : app

        while Date() < deadline, remainingSwipes > 0 {
            let slice = min(0.3, max(0.12, deadline.timeIntervalSinceNow))
            if let link = self.resolveDashboardLink(
                identifier: identifier,
                in: dashboard,
                pollSlice: slice
            ) {
                if link.isHittable {
                    return link
                }
                if remainingSwipes <= 2 {
                    return link
                }
            }

            self.dragScrollUp(on: scroller)
            if remainingSwipes % 2 == 0 {
                scroller.swipeUp(velocity: .slow)
            }
            if remainingSwipes % 5 == 0 {
                app.swipeUp()
            }
            remainingSwipes -= 1
            RunLoop.current.run(until: Date().addingTimeInterval(0.12))
        }

        return self.waitForDashboardLink(
            identifier: identifier,
            in: dashboard,
            timeout: min(2.5, max(0, deadline.timeIntervalSinceNow))
        )
    }

    @MainActor
    private static func resolveDashboardLink(
        identifier: String,
        in dashboard: XCUIElement,
        pollSlice: TimeInterval
    ) -> XCUIElement? {
        let typedSlice = min(pollSlice, 0.12)

        let button = dashboard.buttons.matching(identifier: identifier).firstMatch
        if button.waitForExistence(timeout: typedSlice) {
            return button
        }

        let linkQuery = dashboard.links.matching(identifier: identifier).firstMatch
        if linkQuery.waitForExistence(timeout: typedSlice) {
            return linkQuery
        }

        let cell = dashboard.cells.matching(identifier: identifier).firstMatch
        if cell.waitForExistence(timeout: typedSlice) {
            return cell
        }

        let other = dashboard.otherElements.matching(identifier: identifier).firstMatch
        if other.waitForExistence(timeout: typedSlice) {
            return other
        }

        let cellContaining = dashboard.cells.containing(
            NSPredicate(format: "identifier == %@", identifier)
        ).firstMatch
        if cellContaining.waitForExistence(timeout: typedSlice) {
            return cellContaining
        }

        let fallback = dashboard.descendants(matching: .any).matching(identifier: identifier).firstMatch
        if fallback.waitForExistence(timeout: min(pollSlice, 0.2)) {
            return fallback
        }

        return nil
    }

    @MainActor
    private static func waitForDemoScreen(
        identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval
    ) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let slice = min(0.5, max(0.15, deadline.timeIntervalSinceNow))
            if app.otherElements.matching(identifier: identifier).firstMatch.waitForExistence(timeout: slice) {
                return true
            }
            if app.staticTexts.matching(identifier: identifier).firstMatch.waitForExistence(timeout: slice) {
                return true
            }
            if app.buttons.matching(identifier: identifier).firstMatch.waitForExistence(timeout: slice) {
                return true
            }
            let screenFallback = app.descendants(matching: .any)
                .matching(identifier: identifier)
                .firstMatch
            if screenFallback.waitForExistence(timeout: min(slice, 0.35)) {
                return true
            }
        }
        return false
    }

    @MainActor
    static func scrollToElement(
        _ element: XCUIElement,
        in app: XCUIApplication,
        within scrollContainer: XCUIElement? = nil,
        timeout: TimeInterval = 25,
        maxSwipes: Int = 20
    ) {
        let deadline = Date().addingTimeInterval(timeout)
        var remainingSwipes = maxSwipes
        let scroller: XCUIElement
        if let scrollContainer, scrollContainer.waitForExistence(timeout: 0.5) {
            scroller = scrollContainer
        } else {
            scroller = app
        }

        while Date() < deadline, remainingSwipes > 0 {
            let slice = min(0.35, max(0.12, deadline.timeIntervalSinceNow))
            // Bounded wait — bare `.exists` on large queries can hang CI sims.
            if element.waitForExistence(timeout: slice) {
                if element.isHittable {
                    return
                }
                if remainingSwipes <= 2 {
                    return
                }
            }

            self.dragScrollUp(on: scroller)
            if remainingSwipes % 2 == 0 {
                scroller.swipeUp(velocity: .slow)
            }
            if remainingSwipes % 5 == 0 {
                app.swipeUp()
            }
            remainingSwipes -= 1
            RunLoop.current.run(until: Date().addingTimeInterval(0.12))
        }
    }

    /// Pull the Engineering demos list back to the top before searching mid/lower links.
    @MainActor
    private static func scrollToTop(on scroller: XCUIElement) {
        guard scroller.exists else {
            return
        }
        for _ in 0 ..< 6 {
            self.dragScrollDown(on: scroller)
        }
        scroller.swipeDown(velocity: .fast)
    }

    /// Slow vertical drag — more reliable than `swipeUp` for long Engineering demos lists.
    @MainActor
    private static func dragScrollUp(on scroller: XCUIElement) {
        guard scroller.exists else {
            return
        }
        let start = scroller.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        let end = scroller.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        start.press(forDuration: 0.08, thenDragTo: end)
    }

    @MainActor
    private static func dragScrollDown(on scroller: XCUIElement) {
        guard scroller.exists else {
            return
        }
        let start = scroller.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.22))
        let end = scroller.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        start.press(forDuration: 0.05, thenDragTo: end)
    }
}
