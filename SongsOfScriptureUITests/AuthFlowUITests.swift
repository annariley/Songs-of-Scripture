import XCTest

final class AuthFlowUITests: XCTestCase {

    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    func testLoginScreenAppearsOnLaunch() {
        XCTAssertTrue(app.staticTexts["Songs of Scripture"].exists)
        XCTAssertTrue(app.buttons["Continue with Spotify"].waitForExistence(timeout: 5))
    }

    func testLoginButtonIsAccessible() {
        let loginButton = app.buttons["Sign in with your Spotify account"]
        XCTAssertTrue(loginButton.waitForExistence(timeout: 5))
    }
}

final class NavigationUITests: XCTestCase {

    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["--uitesting", "--authenticated"]
        app.launch()
    }

    func testTabBarExists() {
        XCTAssertTrue(app.tabBars.buttons["Read"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Discover"].exists)
        XCTAssertTrue(app.tabBars.buttons["Profile"].exists)
    }

    func testNavigateToBookList() {
        app.tabBars.buttons["Read"].tap()
        XCTAssertTrue(app.navigationBars["Scripture"].waitForExistence(timeout: 5))
    }
}
