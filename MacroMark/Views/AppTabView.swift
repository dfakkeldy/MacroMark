import SwiftUI
import SwiftData
import MacroMarkKit

struct AppTabView: View {
    @Environment(AppNavigation.self) private var navigation
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(UserDefaultsKey.midnightTimelineEnabled.rawValue) private var midnightTimelineEnabled = false

    var body: some View {
        @Bindable var navigation = navigation

        TabView(selection: $navigation.selectedTab) {
            Tab("Inbox", systemImage: "tray.fill", value: .inbox) {
                InboxView()
                    .tint(nil)
                    .accessibilityIdentifier("inbox.screen")
            }

            Tab("Macros", systemImage: "text.quote", value: .macros) {
                MacroManagerView()
                    .tint(nil)
                    .accessibilityIdentifier("macros.screen")
            }
        }
        // Colours the tab bar only; each tab's own content keeps its usual tint.
        .tint(midnightTimelineEnabled ? TimelinePalette(colorScheme: colorScheme).tabTint : nil)
    }
}

#Preview {
    AppTabView()
        .environment(AppNavigation())
        .modelContainer(for: [Macro.self, ProcessedNote.self], inMemory: true)
}
