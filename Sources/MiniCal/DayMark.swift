import SwiftUI

// One day number with its today and selection marks, shared by the calendar and the preset cards.
struct DayMark: View {
    let number: Int
    var isToday = false
    var isSelected = false
    var isDimmed = false
    // The color of the first event's calendar, when the day has events.
    var eventColor: Color?
    let todayStyle: DayMarkStyle
    let selectionStyle: DayMarkStyle
    let accent: Color
    let cell: CGFloat
    let fontSize: CGFloat

    @Environment(\.colorScheme) private var colorScheme

    // A filled or soft selection takes the background; otherwise today keeps it.
    private var backgroundStyle: DayMarkStyle? {
        if isSelected && (selectionStyle == .filled || selectionStyle == .soft) {
            return selectionStyle
        }
        return isToday ? todayStyle : nil
    }

    var body: some View {
        Text("\(number)")
            .font(.system(size: fontSize, weight: isToday || isSelected ? .semibold : .regular))
            .foregroundStyle(textColor)
            .frame(width: cell, height: cell)
            .background {
                if let style = backgroundStyle {
                    shape(for: style, lineWidth: 1.5)
                }
            }
            .overlay(alignment: .bottom) {
                if let eventColor {
                    Circle()
                        .fill(backgroundStyle == .filled ? Color.white : eventColor.opacity(isDimmed ? 0.5 : 1))
                        .frame(width: 4, height: 4)
                        .padding(.bottom, cell * 0.12)
                }
            }
            .overlay {
                // A ring around the background when both marks fall on the same day.
                if isSelected && selectionStyle == .ring {
                    Circle()
                        .strokeBorder(accent, lineWidth: 2)
                        .padding(backgroundStyle?.hasShape == true ? -3 : 0)
                } else if isToday && isSelected && backgroundStyle?.hasShape == true {
                    Circle()
                        .strokeBorder(accent, lineWidth: 1.5)
                        .padding(-3)
                }
            }
    }

    @ViewBuilder
    private func shape(for style: DayMarkStyle, lineWidth: CGFloat) -> some View {
        switch style {
        case .filled: Circle().fill(accent)
        case .soft: Circle().fill(accent.opacity(0.22))
        case .ring: Circle().strokeBorder(accent, lineWidth: lineWidth)
        case .text: EmptyView()
        }
    }

    private var textColor: Color {
        if backgroundStyle == .filled { return .white }
        guard isToday || isSelected else { return isDimmed ? .secondary : .primary }
        // A dark accent on its own pale tint is hard to read at night.
        if backgroundStyle == .soft && colorScheme == .dark { return .primary }
        return accent
    }
}
