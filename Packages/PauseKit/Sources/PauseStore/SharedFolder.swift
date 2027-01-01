import Foundation

/// The folder the app and the share button both see.
public enum SharedFolder {
    public static let groupName = "group.io.github.suhail369.cartnap"

    public static var url: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupName) ?? .applicationSupportDirectory
    }
}
