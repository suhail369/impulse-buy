import XCTest

/// Starts Cartnap with nothing saved, so every test begins the same way.
@MainActor class UITestCase: XCTestCase {
    let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func launch(_ arguments: String...) {
        app.launchArguments = ["-uitest-store", "memory", "-uitest-pause", "0"] + arguments
        app.launch()
    }

    func button(_ label: String) -> XCUIElement { app.buttons[label] }

    /// Waits until the button is there and a tap would reach it.
    func assertTappable(_ label: String, within seconds: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let ready = expectation(for: NSPredicate(format: "exists == true AND hittable == true AND enabled == true"), evaluatedWith: button(label))
        let result = XCTWaiter().wait(for: [ready], timeout: seconds)
        XCTAssertEqual(result, .completed, "\(label) cannot be tapped", file: file, line: line)
    }
}
