import SwiftUI

struct MenuBarLabel: View {
    let style: MenuLabelStyle
    let customFormat: String
    let date: Date
    let language: CalendarLanguage

    var body: some View {
        if style == .icon {
            Image(systemName: "calendar")
        } else {
            Text(style.text(for: date, customFormat: customFormat, language: language))
        }
    }
}
