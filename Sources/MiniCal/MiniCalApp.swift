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
}

@main
struct MiniCalApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var today = Today()
    @AppStorage(PrefKey.menuLabel) private var menuLabel = MenuLabelStyle.weekdayDay
    @AppStorage(PrefKey.customFormat) private var customFormat = "EEE d MMM"
    @AppStorage(PrefKey.calendarLanguage) private var language = CalendarLanguage.system

    init() {
        // Launch at login is turned on once; after that the settings toggle decides.
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: PrefKey.didSetUpLoginItem) {
            try? SMAppService.mainApp.register()
            defaults.set(true, forKey: PrefKey.didSetUpLoginItem)
        }
    }

    var body: some Scene {
        MenuBarExtra {
            CalendarView(today: today.date)
        } label: {
            MenuBarLabel(style: menuLabel, customFormat: customFormat, date: today.date, language: language)
        }
        .menuBarExtraStyle(.window)
    }
}
