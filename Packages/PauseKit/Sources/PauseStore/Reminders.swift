import Foundation
import PauseCore
import UserNotifications

public enum ReminderPermission: Sendable {
    case notAsked, allowed, denied
}

public protocol ReminderCenter: Sendable {
    func permission() async -> ReminderPermission
    func askPermission() async -> Bool
    func pendingIDs() async -> Set<String>
    func add(id: String, title: String, body: String, after: TimeInterval) async throws
    func remove(ids: Set<String>) async
}

/// "Want a nudge when it's ready?" is asked once. The app and the share button share the answer.
public struct ReminderQuestion {
    private static let key = "answeredRemindersQuestion"
    private let settings: UserDefaults

    public init(settings: UserDefaults) { self.settings = settings }

    public func markAnswered() { settings.set(true, forKey: Self.key) }

    /// True while opening the app would bring the question up.
    public func isOpen(_ permission: ReminderPermission) -> Bool {
        permission == .notAsked && !settings.bool(forKey: Self.key)
    }
}

/// One private reminder per hold, when its wait ends.
public struct Reminders: Sendable {
    /// Apple keeps only 64 waiting reminders per app.
    private static let limit = 60

    private let center: any ReminderCenter
    private let now: @Sendable () -> Date

    public init(center: any ReminderCenter, now: @escaping @Sendable () -> Date = { Date() }) {
        self.center = center
        self.now = now
    }

    /// Makes the waiting reminders match the holds, including holds made before permission was given.
    public func sync(with holds: [Decision]) async {
        let soonest = holds
            .filter { $0.state == .holding && $0.holdEndsAt > now() }
            .sorted { $0.holdEndsAt < $1.holdEndsAt }
            .prefix(Self.limit)
        let old = await center.pendingIDs().subtracting(soonest.map(\.id.uuidString))
        if !old.isEmpty { await center.remove(ids: old) }
        guard await center.permission() == .allowed else { return }
        for hold in soonest { _ = await add(hold) }
    }

    /// Returns true when a reminder was set. Removes the reminder of an item that is already decided.
    public func schedule(_ hold: Decision) async -> Bool {
        guard hold.state == .holding, hold.holdEndsAt > now() else {
            await center.remove(ids: [hold.id.uuidString])
            return false
        }
        guard await center.permission() == .allowed else { return false }
        return await add(hold)
    }

    /// Adding with the same id replaces the earlier reminder.
    private func add(_ hold: Decision) async -> Bool {
        do {
            try await center.add(
                id: hold.id.uuidString,
                title: String(localized: "Something is ready to decide", bundle: .module),
                body: String(localized: "Take a look when it suits you.", bundle: .module),
                after: max(1, hold.holdEndsAt.timeIntervalSince(now()))
            )
            return true
        } catch {
            return false
        }
    }
}

public struct SystemReminderCenter: ReminderCenter {
    private var center: UNUserNotificationCenter { .current() }

    public init() {}

    public func permission() async -> ReminderPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .denied
        default: .allowed
        }
    }

    public func askPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    public func pendingIDs() async -> Set<String> {
        Set(await center.pendingNotificationRequests().map(\.identifier))
    }

    public func add(id: String, title: String, body: String, after: TimeInterval) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: after, repeats: false)
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    public func remove(ids: Set<String>) async {
        center.removePendingNotificationRequests(withIdentifiers: Array(ids))
    }
}

/// Saves, then sets or clears the reminder at once. Leaving halfway through the questions still gets a reminder.
public struct RemindingSaver: DecisionSaving {
    private let saver: any DecisionSaving
    private let reminders: Reminders

    public init(saver: any DecisionSaving, reminders: Reminders) {
        self.saver = saver
        self.reminders = reminders
    }

    public func save(_ decision: Decision) async throws {
        try await saver.save(decision)
        _ = await reminders.schedule(decision)
    }
}
