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
                    .tint(contentTint)
                    .accessibilityIdentifier("inbox.screen")
            }

            Tab("Macros", systemImage: "text.quote", value: .macros) {
                MacroManagerView()
                    .tint(contentTint)
                    .accessibilityIdentifier("macros.screen")
            }
        }
        .tint(tabTint)
    }

    private var tabTint: Color? {
        midnightTimelineEnabled ? TimelinePalette(colorScheme: colorScheme).tabTint : nil
    }

    /// The timeline colours the tab bar only. A nil tint would inherit it, so
    /// put the standard blue back for the screens inside each tab.
    private var contentTint: Color? {
        tabTint == nil ? nil : .blue
    }
}

#Preview {
    AppTabView()
        .environment(AppNavigation())
        .modelContainer(for: [Macro.self, ProcessedNote.self], inMemory: true)
}
