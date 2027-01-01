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

    /// An article in a list. Its label also says how long it takes.
    func article(_ title: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title + ", ")).firstMatch
    }

    /// Scrolls down until a tap would reach it.
    func reach(_ element: XCUIElement, _ name: String, file: StaticString = #filePath, line: UInt = #line) {
        guard element.waitForExistence(timeout: 5) else { return XCTFail("\(name) does not exist", file: file, line: line) }
        for _ in 0..<25 where !element.isHittable { app.swipeUp() }
        XCTAssertTrue(element.isHittable && element.isEnabled, "\(name) cannot be reached", file: file, line: line)
    }

    /// Waits until the element has stopped moving.
    func waitUntilStill(_ element: XCUIElement) {
        var last = CGRect.null
        for _ in 0..<20 where last != element.frame {
            last = element.frame
            Thread.sleep(forTimeInterval: 0.4)
        }
    }

    /// Types into a field, replacing what was there. `settle` adds one touch at the very top of the screen:
    /// the simulator hides its keyboard while a test types and brings it back at the next touch, which would move a button away from that touch.
    func type(_ text: String, into name: String, settle: Bool = true, file: StaticString = #filePath, line: UInt = #line) {
        let field = app.textFields[name]
        XCTAssertTrue(field.waitForExistence(timeout: 5), "There is no field called \(name)", file: file, line: line)
        field.tap()
        let old = (field.value as? String ?? "").count
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old) + text)
        guard settle else { return }
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.005)).tap()
        _ = app.keyboards.firstMatch.waitForExistence(timeout: 2)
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
