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
        assertReachable(button(label), label, seconds, file, line)
    }

    /// Waits until the text is there with nothing covering it. `exists` alone passes on a covered screen.
    func assertVisible(_ text: String, within seconds: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        assertReachable(app.staticTexts[text].firstMatch, text, seconds, file, line)
    }

    /// The goat's last word shows, and "Done" really closes it.
    func assertFinished(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        assertVisible(text, file: file, line: line)
        button("Done").tap()
        XCTAssertTrue(app.staticTexts[text].waitForNonExistence(timeout: 5), "Done did not close \(text)", file: file, line: line)
    }

    private func assertReachable(_ element: XCUIElement, _ name: String, _ seconds: TimeInterval, _ file: StaticString, _ line: UInt) {
        let ready = expectation(for: NSPredicate(format: "exists == true AND hittable == true AND enabled == true"), evaluatedWith: element)
        XCTAssertEqual(XCTWaiter().wait(for: [ready], timeout: seconds), .completed, "\(name) cannot be reached", file: file, line: line)
    }
}
