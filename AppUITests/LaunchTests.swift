import XCTest

final class LaunchTests: XCTestCase {
    @MainActor
    func testHomeScreenAppears() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["REA-Strong"].waitForExistence(timeout: 15))

        // scripts/ios-test.sh exports kept attachments to .ci/ios-test/attachments/.
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "home"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
