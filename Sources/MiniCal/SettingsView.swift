import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @AppStorage(PrefKey.menuLabel) private var menuLabel = MenuLabelStyle.weekdayDay
    @AppStorage(PrefKey.customFormat) private var customFormat = "EEE d MMM"
    @AppStorage(PrefKey.firstWeekday) private var firstWeekday = 2
    @AppStorage(PrefKey.showWeekNumbers) private var showWeekNumbers = false
    @AppStorage(PrefKey.size) private var size = PanelSize.compact
    @AppStorage(PrefKey.material) private var material = PanelMaterial.glass
    @AppStorage(PrefKey.todayStyle) private var todayStyle = DayMarkStyle.filled
    @AppStorage(PrefKey.selectionStyle) private var selectionStyle = DayMarkStyle.ring
    @AppStorage(PrefKey.font) private var font = FontChoice.standard
    @AppStorage(PrefKey.calendarLanguage) private var language = CalendarLanguage.system
    @AppStorage(PrefKey.showEvents) private var showEvents = false

    @ObservedObject private var eventStore = EventStore.shared
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        HStack(spacing: 0) {
            PreviewScene()
                .frame(width: 400)
            Form {
                Section("Menu bar") {
                    Picker("Display", selection: $menuLabel) {
                        ForEach(MenuLabelStyle.allCases) { style in
                            Text(style.pickerTitle(for: Date(), customFormat: customFormat, language: language)).tag(style)
                        }
                    }
                    if menuLabel == .custom {
                        TextField("Format", text: $customFormat)
                        Text("EEE: short weekday, EEEE: full weekday, d: day, MMM: short month, MMMM: full month, w: week.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Style") {
                    PresetRow()
                }

                Section("Customize") {
                    LabeledContent("Color") {
                        AccentRow()
                    }
                    Picker("Today", selection: $todayStyle) {
                        ForEach(DayMarkStyle.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Selected day", selection: $selectionStyle) {
                        ForEach(DayMarkStyle.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Size", selection: $size) {
                        ForEach(PanelSize.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Picker("Transparency", selection: $material) {
                        ForEach(PanelMaterial.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Picker("Font", selection: $font) {
                        ForEach(FontChoice.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Picker("Calendar language", selection: $language) {
                        ForEach(CalendarLanguage.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("First day", selection: $firstWeekday) {
                        Text("Monday").tag(2)
                        Text("Sunday").tag(1)
                    }
                    .pickerStyle(.segmented)
                    Toggle("Week numbers", isOn: $showWeekNumbers)
                }

                Section("Events") {
                    Toggle("Show calendar events", isOn: $showEvents)
                        .onChange(of: showEvents) {
                            if showEvents && !eventStore.hasAccess {
                                Task {
                                    if !(await eventStore.requestAccess()) { showEvents = false }
                                }
                            }
                        }
                    if eventStore.wasDenied {
                        Text("MiniCal can't read your calendars. Allow it in System Settings › Privacy & Security › Calendars.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button("Open System Settings") {
                            EventStore.openPrivacySettings()
                        }
                    }
                }

                Section("General") {
                    Toggle("Open at login", isOn: $launchAtLogin)
                        .onChange(of: launchAtLogin) {
                            setLaunchAtLogin(launchAtLogin)
                        }
                    Button("Quit MiniCal") {
                        NSApp.terminate(nil)
                    }
                }
            }
            .formStyle(.grouped)
            .frame(width: 480)
        }
        .frame(minHeight: 420, maxHeight: .infinity)
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}

// A slice of desktop with the menu bar and the open panel, redrawn as settings change.
private struct PreviewScene: View {
    @AppStorage(PrefKey.menuLabel) private var menuLabel = MenuLabelStyle.weekdayDay
    @AppStorage(PrefKey.customFormat) private var customFormat = "EEE d MMM"
    @AppStorage(PrefKey.calendarLanguage) private var language = CalendarLanguage.system

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [Color(hex: "1F4FA8"), Color(hex: "3A8FD6"), Color(hex: "7CC4E8")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(colors: [Color(hex: "F08A4B"), .clear], center: UnitPoint(x: 0.1, y: 1.1), startRadius: 0, endRadius: 320)
            RadialGradient(colors: [Color(hex: "C2418F"), .clear], center: UnitPoint(x: 0.95, y: 1), startRadius: 0, endRadius: 300)

            VStack(spacing: 10) {
                HStack(spacing: 16) {
                    Spacer()
                    MenuBarLabel(style: menuLabel, customFormat: customFormat, date: Date(), language: language)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(.white.opacity(0.28)))
                    Image(systemName: "wifi")
                    Image(systemName: "battery.75percent")
                    Image(systemName: "switch.2")
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .frame(height: 26)
                .background(.white.opacity(0.12))

                CalendarView(today: Date(), isPreview: true)
                    .padding(.top, 8)
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
    }
}

// Each preset shows a few days drawn in its own style; the active one is outlined.
private struct PresetRow: View {
    @AppStorage(PrefKey.accent) private var accent = AccentChoice.system
    @AppStorage(PrefKey.customAccentHex) private var customAccentHex = "007AFF"
    @AppStorage(PrefKey.todayStyle) private var todayStyle = DayMarkStyle.filled
    @AppStorage(PrefKey.selectionStyle) private var selectionStyle = DayMarkStyle.ring
    @AppStorage(PrefKey.material) private var material = PanelMaterial.glass
    @AppStorage(PrefKey.font) private var font = FontChoice.standard
    @AppStorage(PrefKey.size) private var size = PanelSize.compact

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Preset.allCases) { preset in
                card(for: preset)
            }
        }
        .padding(.vertical, 2)
    }

    private func isActive(_ preset: Preset) -> Bool {
        preset.accent == accent && preset.todayStyle == todayStyle && preset.selectionStyle == selectionStyle
            && preset.material == material && preset.font == font && preset.size == size
    }

    private func card(for preset: Preset) -> some View {
        let active = isActive(preset)
        let color = preset.accent.color(customHex: customAccentHex)
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        return Button {
            preset.apply()
        } label: {
            VStack(spacing: 8) {
                HStack(spacing: 3) {
                    mark(29, isToday: true, preset: preset, color: color)
                    mark(30, isSelected: true, preset: preset, color: color)
                    mark(1, isDimmed: true, preset: preset, color: color)
                }
                .fontDesign(preset.font.design)
                Text(preset.title)
                    .font(.system(size: 12, weight: active ? .semibold : .regular))
                    .foregroundStyle(active ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(shape.fill(Color.primary.opacity(active ? 0.08 : 0.04)))
            .overlay(shape.strokeBorder(active ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: active ? 2 : 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }

    private func mark(_ number: Int, isToday: Bool = false, isSelected: Bool = false, isDimmed: Bool = false, preset: Preset, color: Color) -> some View {
        DayMark(
            number: number,
            isToday: isToday,
            isSelected: isSelected,
            isDimmed: isDimmed,
            todayStyle: preset.todayStyle,
            selectionStyle: preset.selectionStyle,
            accent: color,
            cell: 22,
            fontSize: 10
        )
    }
}

// A row of swatches like the accent picker in System Settings, with the chosen name underneath.
private struct AccentRow: View {
    @AppStorage(PrefKey.accent) private var accent = AccentChoice.system
    @AppStorage(PrefKey.customAccentHex) private var customAccentHex = "007AFF"

    private let allChoices: [AccentChoice] = [.system, .blue, .purple, .pink, .red, .orange, .yellow, .green, .graphite, .custom]

    // A fixed swatch that looks like the macOS accent color would only repeat the first swatch, so it is hidden.
    private var palette: [AccentChoice] {
        allChoices.filter { choice in
            choice == accent || !Self.looksLikeSystemAccent(choice.color(customHex: customAccentHex))
                || choice == .system || choice == .custom
        }
    }

    private static func looksLikeSystemAccent(_ color: Color) -> Bool {
        guard let system = NSColor.controlAccentColor.usingColorSpace(.sRGB),
              let other = NSColor(color).usingColorSpace(.sRGB) else { return false }
        let distance = abs(system.redComponent - other.redComponent)
            + abs(system.greenComponent - other.greenComponent)
            + abs(system.blueComponent - other.blueComponent)
        return distance < 0.25
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 4) {
                ForEach(palette) { choice in
                    swatch(for: choice)
                }
            }
            Text(accent.title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func swatch(for choice: AccentChoice) -> some View {
        let isChosen = accent == choice
        return Button {
            accent = choice
            if choice == .custom {
                ColorPanelBridge.shared.open(with: customAccentHex)
            }
        } label: {
            ZStack {
                fill(for: choice)
                    .frame(width: 18, height: 18)
                    .overlay(Circle().strokeBorder(.black.opacity(0.12), lineWidth: 0.5))
                if choice == .custom && isChosen {
                    Circle()
                        .fill(Color(hex: customAccentHex))
                        .frame(width: 9, height: 9)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1.5))
                }
                if isChosen {
                    Circle()
                        .strokeBorder(Color.primary.opacity(0.55), lineWidth: 2)
                        .frame(width: 26, height: 26)
                }
            }
            .frame(width: 28, height: 28)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(choice.title)
    }

    @ViewBuilder
    private func fill(for choice: AccentChoice) -> some View {
        switch choice {
        case .system:
            Circle().fill(Color.accentColor)
        case .custom:
            Circle().fill(AngularGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple, .red], center: .center))
        default:
            Circle().fill(choice.color(customHex: customAccentHex))
        }
    }
}

// Sends colors picked in the system color panel to the custom accent setting.
private final class ColorPanelBridge: NSObject {
    static let shared = ColorPanelBridge()

    func open(with hex: String) {
        let panel = NSColorPanel.shared
        panel.showsAlpha = false
        panel.color = NSColor(Color(hex: hex))
        panel.setTarget(self)
        panel.setAction(#selector(colorChanged(_:)))
        panel.orderFront(nil)
    }

    @objc private func colorChanged(_ sender: NSColorPanel) {
        UserDefaults.standard.set(Color(nsColor: sender.color).hex, forKey: PrefKey.customAccentHex)
        UserDefaults.standard.set(AccentChoice.custom.rawValue, forKey: PrefKey.accent)
    }
}
