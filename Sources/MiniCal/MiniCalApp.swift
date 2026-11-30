import ServiceManagement
import SwiftUI

@MainActor
final class Today: ObservableObject {
    @Published var date = Date()

    init() {
        NotificationCenter.default.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.date = Date() }
        }
    }

    var shortLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "EEE d"
        return formatter.string(from: date)
    }
}

@main
struct MiniCalApp: App {
    @StateObject private var today = Today()

    init() {
        try? SMAppService.mainApp.register()
    }

    var body: some Scene {
        MenuBarExtra {
            CalendarView(today: today.date)
        } label: {
            Text(today.shortLabel)
        }
        .menuBarExtraStyle(.window)
    }
}
