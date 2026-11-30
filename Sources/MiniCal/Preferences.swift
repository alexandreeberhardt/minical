import AppKit
import SwiftUI

enum PrefKey {
    static let menuLabel = "menuLabel"
    static let customFormat = "customFormat"
    static let firstWeekday = "firstWeekday"
    static let showWeekNumbers = "showWeekNumbers"
    static let size = "size"
    static let material = "material"
    static let accent = "accent"
    static let customAccentHex = "customAccentHex"
    static let todayStyle = "todayStyle"
    static let selectionStyle = "selectionStyle"
    static let font = "font"
    static let calendarLanguage = "calendarLanguage"
    static let showEvents = "showEvents"
    static let didSetUpLoginItem = "didSetUpLoginItem"
}

// The language of dates in the panel and the menu bar, independent of the interface language.
enum CalendarLanguage: String, CaseIterable, Identifiable {
    case system, en, fr, es, de, it, pt
    var id: Self { self }

    var locale: Locale {
        self == .system ? Locale.autoupdatingCurrent : Locale(identifier: rawValue)
    }

    // Each language is named in itself, so it can be found by someone who reads it.
    var title: String {
        guard self != .system else {
            let current = Locale.autoupdatingCurrent
            let name = current.localizedString(forLanguageCode: current.language.languageCode?.identifier ?? "en") ?? ""
            return String(localized: "System") + " (" + name.capitalized(with: current) + ")"
        }
        return (locale.localizedString(forLanguageCode: rawValue) ?? rawValue).capitalized(with: locale)
    }

    // Short prefix for week numbers, such as W48 in English or S48 in French.
    var weekPrefix: String {
        switch locale.language.languageCode?.identifier {
        case "fr", "es", "it", "pt": "S"
        case "de": "KW"
        default: "W"
        }
    }
}

enum MenuLabelStyle: String, CaseIterable, Identifiable {
    case weekdayDay, dayMonth, full, week, icon, custom
    var id: Self { self }

    func text(for date: Date, customFormat: String, language: CalendarLanguage) -> String {
        let formatter = DateFormatter()
        formatter.locale = language.locale
        switch self {
        case .weekdayDay: formatter.setLocalizedDateFormatFromTemplate("EEEd")
        case .dayMonth: formatter.setLocalizedDateFormatFromTemplate("dMMM")
        case .full: formatter.setLocalizedDateFormatFromTemplate("EEEdMMM")
        case .week: formatter.dateFormat = "'\(language.weekPrefix)'w"
        case .icon: return ""
        case .custom: formatter.dateFormat = customFormat.isEmpty ? "EEE d" : customFormat
        }
        return formatter.string(from: date)
    }

    func pickerTitle(for date: Date, customFormat: String, language: CalendarLanguage) -> String {
        switch self {
        case .icon: return String(localized: "Icon only")
        case .custom: return String(localized: "Custom")
        default: return text(for: date, customFormat: customFormat, language: language)
        }
    }
}

enum PanelSize: String, CaseIterable, Identifiable {
    case compact, standard, large
    var id: Self { self }

    var title: String {
        switch self {
        case .compact: String(localized: "Compact")
        case .standard: String(localized: "Standard")
        case .large: String(localized: "Large")
        }
    }

    var cell: CGFloat {
        switch self {
        case .compact: 28
        case .standard: 32
        case .large: 38
        }
    }

    var dayFont: CGFloat {
        switch self {
        case .compact: 12
        case .standard: 13
        case .large: 15
        }
    }
}

enum PanelMaterial: String, CaseIterable, Identifiable {
    case glass, frosted, opaque
    var id: Self { self }

    var title: String {
        switch self {
        case .glass: String(localized: "Glass")
        case .frosted: String(localized: "Frosted")
        case .opaque: String(localized: "Opaque")
        }
    }
}

enum AccentChoice: String, CaseIterable, Identifiable {
    case system, blue, googleBlue, purple, pink, red, orange, yellow, green, graphite, custom
    var id: Self { self }

    var title: String {
        switch self {
        case .system: String(localized: "macOS accent color")
        case .blue: String(localized: "Blue")
        case .googleBlue: String(localized: "Google blue")
        case .purple: String(localized: "Purple")
        case .pink: String(localized: "Pink")
        case .red: String(localized: "Red")
        case .orange: String(localized: "Orange")
        case .yellow: String(localized: "Yellow")
        case .green: String(localized: "Green")
        case .graphite: String(localized: "Graphite")
        case .custom: String(localized: "Custom color")
        }
    }

    func color(customHex: String) -> Color {
        switch self {
        case .system: .accentColor
        case .blue: Color(hex: "007AFF")
        case .googleBlue: Color(hex: "0B57D0")
        case .purple: Color(hex: "A550A7")
        case .pink: Color(hex: "F74F9E")
        case .red: Color(hex: "E0383E")
        case .orange: Color(hex: "F7821B")
        case .yellow: Color(hex: "FCB827")
        case .green: Color(hex: "62BA46")
        case .graphite: Color(hex: "8C8C8C")
        case .custom: Color(hex: customHex)
        }
    }
}

// How a day is marked; today and the selected day each use one of these.
enum DayMarkStyle: String, CaseIterable, Identifiable {
    case filled, soft, ring, text
    var id: Self { self }

    var title: String {
        switch self {
        case .filled: String(localized: "Filled circle")
        case .soft: String(localized: "Soft circle")
        case .ring: String(localized: "Ring")
        case .text: String(localized: "Colored number")
        }
    }

    var hasShape: Bool {
        self != .text
    }
}

enum FontChoice: String, CaseIterable, Identifiable {
    case standard, rounded, mono
    var id: Self { self }

    var title: String {
        switch self {
        case .standard: String(localized: "SF Pro")
        case .rounded: String(localized: "Rounded")
        case .mono: String(localized: "Monospaced")
        }
    }

    var design: Font.Design {
        switch self {
        case .standard: .default
        case .rounded: .rounded
        case .mono: .monospaced
        }
    }
}

enum Preset: String, CaseIterable, Identifiable {
    case standard, google, minimal, soft
    var id: Self { self }

    var title: String {
        switch self {
        case .standard: String(localized: "Default")
        case .google: String(localized: "Google")
        case .minimal: String(localized: "Minimal")
        case .soft: String(localized: "Soft")
        }
    }

    var accent: AccentChoice {
        switch self {
        case .standard: .system
        case .google: .googleBlue
        case .minimal: .graphite
        case .soft: .pink
        }
    }

    var todayStyle: DayMarkStyle {
        switch self {
        case .standard: .filled
        case .google, .soft: .soft
        case .minimal: .text
        }
    }

    var selectionStyle: DayMarkStyle {
        switch self {
        case .standard, .minimal: .ring
        case .google, .soft: .filled
        }
    }

    var material: PanelMaterial {
        self == .google ? .frosted : .glass
    }

    var font: FontChoice {
        self == .soft ? .rounded : .standard
    }

    var size: PanelSize {
        switch self {
        case .standard, .minimal: .compact
        case .google, .soft: .standard
        }
    }

    func apply() {
        let defaults = UserDefaults.standard
        defaults.set(accent.rawValue, forKey: PrefKey.accent)
        defaults.set(todayStyle.rawValue, forKey: PrefKey.todayStyle)
        defaults.set(selectionStyle.rawValue, forKey: PrefKey.selectionStyle)
        defaults.set(material.rawValue, forKey: PrefKey.material)
        defaults.set(font.rawValue, forKey: PrefKey.font)
        defaults.set(size.rawValue, forKey: PrefKey.size)
    }
}

extension Color {
    init(hex: String) {
        let value = UInt32(hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")), radix: 16) ?? 0x007AFF
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }

    var hex: String {
        guard let color = NSColor(self).usingColorSpace(.sRGB) else { return "007AFF" }
        let red = Int((color.redComponent * 255).rounded())
        let green = Int((color.greenComponent * 255).rounded())
        let blue = Int((color.blueComponent * 255).rounded())
        return String(format: "%02X%02X%02X", red, green, blue)
    }
}
