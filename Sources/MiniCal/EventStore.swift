import AppKit
import EventKit

// Reads events from the macOS calendars, only once the user has turned the option on.
@MainActor
final class EventStore: ObservableObject {
    static let shared = EventStore()

    @Published private(set) var hasAccess = EventStore.currentStatus == .fullAccess
    @Published private(set) var wasDenied = EventStore.currentStatus == .denied || EventStore.currentStatus == .restricted
    @Published private(set) var events: [EKEvent] = []

    private let store = EKEventStore()
    private var loadedInterval: DateInterval?

    private static var currentStatus: EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    private init() {
        NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    // Returns whether access was granted. macOS asks the user only the first time.
    func requestAccess() async -> Bool {
        let granted = (try? await store.requestFullAccessToEvents()) ?? false
        hasAccess = granted
        wasDenied = !granted
        reload()
        return granted
    }

    // An ad hoc signed app counts as a new app after each update, so macOS forgets the access.
    // Asks again at launch when events are on and macOS has not decided yet.
    func requestAccessIfNeeded() async {
        guard UserDefaults.standard.bool(forKey: PrefKey.showEvents),
              EventStore.currentStatus == .notDetermined else { return }
        if !(await requestAccess()) {
            UserDefaults.standard.set(false, forKey: PrefKey.showEvents)
        }
    }

    func load(_ interval: DateInterval) {
        loadedInterval = interval
        reload()
    }

    func events(on day: Date, calendar: Calendar) -> [EKEvent] {
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        return events.filter { $0.startDate < end && $0.endDate > start }
    }

    private func reload() {
        let status = EventStore.currentStatus
        hasAccess = status == .fullAccess
        wasDenied = status == .denied || status == .restricted
        guard hasAccess, let interval = loadedInterval else {
            events = []
            return
        }
        let predicate = store.predicateForEvents(withStart: interval.start, end: interval.end, calendars: nil)
        events = store.events(matching: predicate).sorted { first, second in
            if first.isAllDay != second.isAllDay { return first.isAllDay }
            return first.startDate < second.startDate
        }
    }

    static func openPrivacySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
            NSWorkspace.shared.open(url)
        }
    }
}
