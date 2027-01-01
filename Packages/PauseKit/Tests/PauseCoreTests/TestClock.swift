import Foundation

func calendar(_ zone: String) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: zone)!
    return calendar
}

let india = calendar("Asia/Kolkata")
let newYork = calendar("America/New_York")

/// Reads "2027-01-04 14:00" as local time in the given calendar.
func at(_ text: String, _ calendar: Calendar = india) -> Date {
    let numbers = text.split { !$0.isNumber }.map { Int($0)! }
    return calendar.date(from: DateComponents(
        year: numbers[0], month: numbers[1], day: numbers[2], hour: numbers[3], minute: numbers[4]
    ))!
}
