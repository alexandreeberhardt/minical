import EventKit
import SwiftUI

struct CalendarView: View {
    let today: Date
    var isPreview = false

    @AppStorage(PrefKey.firstWeekday) private var firstWeekday = 2
    @AppStorage(PrefKey.showWeekNumbers) private var showWeekNumbers = false
    @AppStorage(PrefKey.size) private var size = PanelSize.compact
    @AppStorage(PrefKey.material) private var material = PanelMaterial.glass
    @AppStorage(PrefKey.accent) private var accentChoice = AccentChoice.system
    @AppStorage(PrefKey.customAccentHex) private var customAccentHex = "007AFF"
    @AppStorage(PrefKey.todayStyle) private var todayStyle = DayMarkStyle.filled
    @AppStorage(PrefKey.selectionStyle) private var selectionStyle = DayMarkStyle.ring
    @AppStorage(PrefKey.font) private var font = FontChoice.standard
    @AppStorage(PrefKey.calendarLanguage) private var language = CalendarLanguage.system
    @AppStorage(PrefKey.showEvents) private var showEvents = false

    @ObservedObject private var eventStore = EventStore.shared

    @State private var shownMonth = Date()
    @State private var selectedDay: Date?

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = language.locale
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private var accent: Color {
        accentChoice.color(customHex: customAccentHex)
    }

    private var weekdayLetters: [String] {
        let formatter = DateFormatter()
        formatter.locale = language.locale
        let sundayFirst = formatter.veryShortStandaloneWeekdaySymbols ?? ["S", "M", "T", "W", "T", "F", "S"]
        return (0..<7).map { sundayFirst[($0 + firstWeekday - 1) % 7] }
    }

    private var columns: [GridItem] {
        let count = showWeekNumbers ? 8 : 7
        return Array(repeating: GridItem(.fixed(size.cell), spacing: 4), count: count)
    }

    private var gridWidth: CGFloat {
        let count = CGFloat(columns.count)
        return count * size.cell + (count - 1) * 4
    }

    private var eventsShown: Bool {
        showEvents && eventStore.hasAccess
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            LazyVGrid(columns: columns, spacing: 4) {
                if showWeekNumbers {
                    weekdayLabel(language.weekPrefix).foregroundStyle(.tertiary)
                }
                ForEach(Array(weekdayLetters.enumerated()), id: \.offset) { _, letter in
                    weekdayLabel(letter).foregroundStyle(.secondary)
                }
                ForEach(weeksToShow(), id: \.self) { week in
                    if showWeekNumbers {
                        Text("\(isoWeekNumber(of: week))")
                            .font(.system(size: size.dayFont - 2, weight: .medium))
                            .foregroundStyle(.tertiary)
                    }
                    ForEach(daysOfWeek(startingAt: week), id: \.self) { day in
                        dayCell(day)
                    }
                }
            }
            if eventsShown {
                EventList(
                    events: eventStore.events(on: selectedDay ?? today, calendar: calendar),
                    locale: language.locale,
                    fontSize: size.dayFont
                )
                .frame(width: gridWidth, alignment: .leading)
                .padding(.horizontal, 4)
            }
        }
        .padding(12)
        .fontDesign(font.design)
        .fixedSize()
        .background { panelBackground }
        .onChange(of: today) {
            shownMonth = today
        }
        .task(id: EventRequest(month: shownMonth, enabled: eventsShown, firstWeekday: firstWeekday)) {
            loadEvents()
        }
    }

    private var header: some View {
        HStack {
            Button(action: goToToday) {
                Text(monthTitle)
                    .font(.system(size: size.dayFont + 2, weight: .semibold))
            }
            .buttonStyle(.plain)
            .help("Back to today")

            Spacer()

            monthButton(systemImage: "chevron.left", offset: -1)
            monthButton(systemImage: "chevron.right", offset: 1)
        }
        .padding(.horizontal, 4)
    }

    private func weekdayLabel(_ letter: String) -> some View {
        Text(letter)
            .font(.system(size: size.dayFont - 1, weight: .medium))
            .frame(height: 22)
    }

    private func monthButton(systemImage: String, offset: Int) -> some View {
        Button {
            if let month = calendar.date(byAdding: .month, value: offset, to: shownMonth) {
                shownMonth = month
            }
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 26, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
    }

    private func dayCell(_ day: Date) -> some View {
        Button {
            selectedDay = day
        } label: {
            DayMark(
                number: calendar.component(.day, from: day),
                isToday: calendar.isDate(day, inSameDayAs: today),
                isSelected: selectedDay.map { calendar.isDate(day, inSameDayAs: $0) } ?? false,
                isDimmed: !calendar.isDate(day, equalTo: shownMonth, toGranularity: .month),
                eventColor: eventColor(on: day),
                todayStyle: todayStyle,
                selectionStyle: selectionStyle,
                accent: accent,
                cell: size.cell,
                fontSize: size.dayFont
            )
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }

    // In the menu bar the system draws the glass; the preview has to draw it itself.
    @ViewBuilder
    private var panelBackground: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        if isPreview {
            Group {
                switch material {
                case .glass: shape.fill(.regularMaterial)
                case .frosted: shape.fill(.thickMaterial)
                case .opaque: shape.fill(Color(nsColor: .windowBackgroundColor))
                }
            }
            .overlay(shape.strokeBorder(.white.opacity(0.25), lineWidth: 1))
            .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
        } else {
            switch material {
            case .glass: Color.clear
            case .frosted: Color(nsColor: .windowBackgroundColor).opacity(0.6)
            case .opaque: Color(nsColor: .windowBackgroundColor)
            }
        }
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = language.locale
        formatter.setLocalizedDateFormatFromTemplate("LLLLyyyy")
        let title = formatter.string(from: shownMonth)
        return title.prefix(1).uppercased(with: language.locale) + title.dropFirst()
    }

    private func eventColor(on day: Date) -> Color? {
        guard eventsShown, let event = eventStore.events(on: day, calendar: calendar).first else { return nil }
        return Color(nsColor: event.calendar.color)
    }

    private func loadEvents() {
        guard eventsShown, let start = weeksToShow().first,
              let end = calendar.date(byAdding: .day, value: 42, to: start) else { return }
        eventStore.load(DateInterval(start: start, end: end))
    }

    private func goToToday() {
        shownMonth = today
        selectedDay = nil
    }

    // Six full weeks, starting on the first weekday on or before the 1st of the month.
    private func weeksToShow() -> [Date] {
        let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: shownMonth))!
        let weekdayOfFirst = calendar.component(.weekday, from: firstOfMonth)
        let daysBefore = (weekdayOfFirst - calendar.firstWeekday + 7) % 7
        let gridStart = calendar.date(byAdding: .day, value: -daysBefore, to: firstOfMonth)!
        return (0..<6).map { calendar.date(byAdding: .day, value: $0 * 7, to: gridStart)! }
    }

    private func daysOfWeek(startingAt start: Date) -> [Date] {
        (0..<7).map { calendar.date(byAdding: .day, value: $0, to: start)! }
    }

    // The Thursday of a row always falls in the ISO week the row belongs to.
    private func isoWeekNumber(of weekStart: Date) -> Int {
        let offsetToThursday = (5 - calendar.firstWeekday + 7) % 7
        let thursday = calendar.date(byAdding: .day, value: offsetToThursday, to: weekStart)!
        return Calendar(identifier: .iso8601).component(.weekOfYear, from: thursday)
    }
}

// What the loaded events depend on; a change reloads them.
private struct EventRequest: Equatable {
    let month: Date
    let enabled: Bool
    let firstWeekday: Int
}

// The events of one day under the grid: all-day events first, then by start time.
private struct EventList: View {
    let events: [EKEvent]
    let locale: Locale
    let fontSize: CGFloat

    private let maxRows = 5

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Divider()
            if events.isEmpty {
                Text("No events")
                    .foregroundStyle(.secondary)
            }
            ForEach(events.prefix(maxRows), id: \.calendarItemIdentifier) { event in
                row(for: event)
            }
            if events.count > maxRows {
                Text(String(localized: "\(events.count - maxRows) more"))
                    .foregroundStyle(.secondary)
            }
        }
        .font(.system(size: fontSize - 1))
    }

    private func row(for event: EKEvent) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color(nsColor: event.calendar.color))
                .frame(width: 6, height: 6)
            Text(time(of: event))
                .foregroundStyle(.secondary)
                .monospacedDigit()
            Text(event.title ?? "")
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }

    private func time(of event: EKEvent) -> String {
        if event.isAllDay { return String(localized: "All day") }
        return event.startDate.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(locale))
    }
}
