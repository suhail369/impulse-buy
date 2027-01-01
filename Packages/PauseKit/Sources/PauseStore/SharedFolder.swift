import Foundation

/// The folder the app and the share button both see.
public enum SharedFolder {
    public static let groupName = "group.io.github.suhail369.cartnap"

    public static var url: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupName) ?? .applicationSupportDirectory
    }

    /// Answers both of them need, such as whether reminders were already offered.
    public static var settings: UserDefaults { UserDefaults(suiteName: groupName) ?? .standard }

    public static var inbox: URL { url.appending(path: "Inbox", directoryHint: .isDirectory) }
    public static var photos: URL { url.appending(path: "Photos", directoryHint: .isDirectory) }
}
