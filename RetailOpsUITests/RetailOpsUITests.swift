import XCTest

final class RetailOpsUITests: XCTestCase {
    func testDemoLoginShowsDashboard() {
        let app = XCUIApplication(); app.launch()
        app.buttons["auth.signIn"].tap()
        XCTAssertTrue(app.tabBars.buttons["Inventory"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.tabBars.buttons["Orders"].exists)
    }
}

