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
                    .tint(tabTint == nil ? nil : .blue)
                    .accessibilityIdentifier("inbox.screen")
            }

            Tab("Macros", systemImage: "text.quote", value: .macros) {
                MacroManagerView()
                    .accessibilityIdentifier("macros.screen")
            }
        }
        .tint(tabTint)
    }

    /// Colours the tab bar while the timeline is showing. A tab view's tint also
    /// reaches the screens inside it, so the Macros tab gets none at all and the
    /// Inbox puts the standard blue back for note details and the composer.
    private var tabTint: Color? {
        guard midnightTimelineEnabled, navigation.selectedTab == .inbox else { return nil }
        return TimelinePalette(colorScheme: colorScheme).tabTint
    }
}

#Preview {
    AppTabView()
        .environment(AppNavigation())
        .modelContainer(for: [Macro.self, ProcessedNote.self], inMemory: true)
}
