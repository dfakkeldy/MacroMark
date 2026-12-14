import SwiftUI
import MacroMarkKit

/// Colours for the optional "Midnight timeline" Inbox. Dark mode has its own
/// midnight set; light mode uses the same system colours as the classic Inbox.
struct TimelinePalette {
    let background: Color
    let card: Color
    let rail: Color
    let secondaryInk: Color
    /// Exported state and the chosen filter.
    let exported: Color
    let selectedFilter: Color
    /// Tints that differ from the system's; nil keeps today's.
    let tabTint: Color?
    let editTint: Color?

    /// The stuck-note card looks the same in both modes, so its ink is fixed.
    static let stuckCard = Color(red: 1, green: 0.808, blue: 0.412)
    static let stuckPill = Color(red: 1, green: 0.91, blue: 0.718)
    static let stuckInk = Color(red: 0.141, green: 0.098, blue: 0.024)
    static let stuckSecondaryInk = Color(red: 0.314, green: 0.251, blue: 0.114)

    static let mint = Color(red: 0.514, green: 0.894, blue: 0.78)

    init(colorScheme: ColorScheme) {
        if colorScheme == .dark {
            background = Color(red: 0.063, green: 0.078, blue: 0.11)
            card = Color(red: 0.114, green: 0.141, blue: 0.188)
            rail = Color(red: 0.263, green: 0.325, blue: 0.392)
            secondaryInk = Color(red: 0.729, green: 0.765, blue: 0.824)
            exported = Self.mint
            selectedFilter = Self.mint
            tabTint = Self.mint
            editTint = Color(red: 0.651, green: 0.78, blue: 1)
        } else {
            background = Color(uiColor: .systemGroupedBackground)
            card = Color(uiColor: .secondarySystemGroupedBackground)
            rail = Color(uiColor: .systemGray3)
            secondaryInk = .secondary
            // System green is too faint for small text on this background.
            exported = Color(red: 0.11, green: 0.44, blue: 0.2)
            selectedFilter = .accentColor
            tabTint = nil
            editTint = nil
        }
    }
}

/// One note on the timeline: hung on the rail, or a yellow card when stuck.
struct TimelineNoteRow: View {
    let note: ProcessedNote
    let palette: TimelinePalette

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .footnote) private var scaledNodeSize = 20.0

    private var nodeSize: Double { min(scaledNodeSize, 32) }
    private var railWidth: Double { nodeSize + 8 }

    private var dateText: String {
        note.createdAt.formatted(date: .abbreviated, time: .shortened)
    }

    var body: some View {
        Group {
            if note.isStuck {
                stuckCard
            } else {
                railRow
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.accessibilityLabel(for: note))
    }

    /// Same words, in the same order, as the classic row reads out.
    static func accessibilityLabel(for note: ProcessedNote) -> String {
        var parts = [note.text, note.createdAt.formatted(date: .abbreviated, time: .shortened)]
        if note.transcriptionPartial {
            parts.append("Incomplete")
        }
        parts.append(note.exportStatus.displayName)
        return parts.joined(separator: ", ")
    }

    // MARK: On the rail

    private var railRow: some View {
        let isExported = note.exportStatus == .exported

        return HStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: isExported ? "checkmark.circle" : note.exportStatus.systemImage)
                    .font(.system(size: nodeSize))
                    .foregroundStyle(isExported ? palette.exported : palette.secondaryInk)
                    .frame(width: railWidth)
                    .padding(.vertical, 2)
                    .background(palette.background)

                VStack(alignment: .leading, spacing: 8) {
                    sideBySideOrStacked(spacing: 12) {
                        Text(dateText)
                            .foregroundStyle(palette.secondaryInk)
                        Text(note.exportStatus.displayName)
                            .bold()
                            .foregroundStyle(isExported ? palette.exported : palette.secondaryInk)
                    }
                    .font(.footnote)

                    noteText
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            chevron
        }
        .padding(.top, 14)
        .padding(.bottom, 22)
        .background(alignment: .leading) {
            palette.rail
                .frame(width: 2)
                .frame(width: railWidth)
        }
    }

    // MARK: Stuck

    private var stuckCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            if note.transcriptionPartial {
                // Fixed sizes make the side-by-side version report its true
                // width, so a long state moves below instead of being cut short.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 0) {
                        stuckHeading("Incomplete", systemImage: "exclamationmark.triangle")
                            .fixedSize()
                        Spacer(minLength: 8)
                        statePill
                            .fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        stuckHeading("Incomplete", systemImage: "exclamationmark.triangle")
                        statePill
                    }
                }
            } else {
                stuckHeading(note.exportStatus.displayName, systemImage: note.exportStatus.systemImage)
            }

            HStack(spacing: 6) {
                noteText
                    .frame(maxWidth: .infinity, alignment: .leading)
                chevron
            }

            Text(dateText)
                .font(.footnote)
                .foregroundStyle(TimelinePalette.stuckSecondaryInk)
        }
        .foregroundStyle(TimelinePalette.stuckInk)
        .padding(.horizontal, 15)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TimelinePalette.stuckCard, in: .rect(cornerRadius: 21))
        .padding(.vertical, 4)
    }

    private func stuckHeading(_ words: String, systemImage: String) -> some View {
        iconAndWords(words, systemImage: systemImage)
            .font(.title2.bold())
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private var statePill: some View {
        iconAndWords(note.exportStatus.displayName, systemImage: note.exportStatus.systemImage)
            .font(.subheadline.bold())
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(TimelinePalette.stuckPill, in: .rect(cornerRadius: 18))
    }

    // MARK: Pieces

    /// Typewriter lettering for the note only. It fits fewer words on a line,
    /// so the largest text sizes get extra lines.
    private var noteText: some View {
        Text(note.text)
            .font(.system(.subheadline, design: .monospaced))
            .tracking(-0.5)
            .lineSpacing(3)
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 6 : 3)
    }

    /// `Label` inside a `List` reserves a wide icon column, which cut the words short.
    private func iconAndWords(_ words: String, systemImage: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(words)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.forward")
            .font(.footnote.bold())
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func sideBySideOrStacked(
        spacing: Double,
        @ViewBuilder content: () -> some View
    ) -> some View {
        let content = content()
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: spacing) { content }
                .lineLimit(1)
            VStack(alignment: .leading, spacing: 6) { content }
        }
    }
}

/// The four status filters as underlined tabs, all readable in full.
struct TimelineFilterBar: View {
    @Binding var selection: InboxStatusFilter
    let palette: TimelinePalette

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                ForEach(InboxStatusFilter.allCases) { filter in
                    button(for: filter)
                    if filter != InboxStatusFilter.allCases.last {
                        Spacer(minLength: 0)
                    }
                }
            }
            .background(alignment: .bottom) {
                palette.rail.frame(height: 1)
            }
            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 4) {
                GridRow {
                    button(for: .all)
                    button(for: .exported)
                }
                GridRow {
                    button(for: .needsAttention)
                    button(for: .unexported)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(InboxStatusFilter.allCases) { button(for: $0) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Status")
    }

    private func button(for filter: InboxStatusFilter) -> some View {
        let isSelected = filter == selection

        return Button {
            selection = filter
        } label: {
            // Always take up the bold width, so choosing a filter can't shift the row.
            Text(filter.rawValue)
                .bold()
                .hidden()
                .overlay {
                    Text(filter.rawValue)
                        .bold(isSelected)
                        .foregroundStyle(isSelected ? palette.selectedFilter : .primary)
                }
                .font(.footnote)
                .padding(.horizontal, 8)
                .frame(minWidth: 44, minHeight: 44)
                .overlay(alignment: .bottom) {
                    if isSelected {
                        palette.selectedFilter.frame(height: 3)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
