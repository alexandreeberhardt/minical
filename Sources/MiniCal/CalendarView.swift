import SwiftUI

struct CalendarView: View {
    let today: Date
    @State private var shownMonth = Date()
    @State private var selectedDay: Date?

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "fr_FR")
        calendar.firstWeekday = 2
        return calendar
    }()

    private let weekdayLetters = ["L", "M", "M", "J", "V", "S", "D"]
    private let columns = Array(repeating: GridItem(.fixed(28), spacing: 4), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(weekdayLetters.enumerated()), id: \.offset) { _, letter in
                    Text(letter)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(height: 22)
                }
                ForEach(daysToShow(), id: \.self) { day in
                    dayCell(day)
                }
            }
        }
        .padding(12)
        .fixedSize()
        .onChange(of: today) {
            shownMonth = today
        }
    }

    private var header: some View {
        HStack {
            Button(action: goToToday) {
                Text(monthTitle)
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.plain)
            .help("Revenir à aujourd'hui")

            Spacer()

            monthButton(systemImage: "chevron.left", offset: -1)
            monthButton(systemImage: "chevron.right", offset: 1)
        }
        .padding(.horizontal, 4)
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
        let isToday = calendar.isDate(day, inSameDayAs: today)
        let isSelected = selectedDay.map { calendar.isDate(day, inSameDayAs: $0) } ?? false
        let isInShownMonth = calendar.isDate(day, equalTo: shownMonth, toGranularity: .month)

        return Button {
            selectedDay = day
        } label: {
            Text("\(calendar.component(.day, from: day))")
                .font(.system(size: 12, weight: isToday || isSelected ? .semibold : .regular))
                .foregroundStyle(textColor(isToday: isToday, isSelected: isSelected, isInShownMonth: isInShownMonth))
                .frame(width: 28, height: 28)
                .background {
                    if isToday {
                        Circle().fill(Color.accentColor)
                    }
                }
                .overlay {
                    if isSelected {
                        Circle()
                            .strokeBorder(Color.accentColor, lineWidth: 2)
                            .padding(isToday ? -3 : 0)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private func textColor(isToday: Bool, isSelected: Bool, isInShownMonth: Bool) -> Color {
        if isToday { return .white }
        if isSelected { return .accentColor }
        return isInShownMonth ? .primary : .secondary
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: shownMonth).capitalized(with: formatter.locale)
    }

    private func goToToday() {
        shownMonth = today
        selectedDay = nil
    }

    // Six full weeks, starting on the first weekday on or before the 1st of the month.
    private func daysToShow() -> [Date] {
        let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: shownMonth))!
        let weekdayOfFirst = calendar.component(.weekday, from: firstOfMonth)
        let daysBefore = (weekdayOfFirst - calendar.firstWeekday + 7) % 7
        let gridStart = calendar.date(byAdding: .day, value: -daysBefore, to: firstOfMonth)!
        return (0..<42).map { calendar.date(byAdding: .day, value: $0, to: gridStart)! }
    }
}
