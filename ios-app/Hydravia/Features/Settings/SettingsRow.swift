import SwiftUI

/// The one shape every Settings row takes, so the page reads as one piece:
/// the option's name in `textPrimary`, what it is set to or why in
/// `textSecondary` (the line under the name, and the value on the right),
/// and the row's accessory (chevron, link arrow, lock) in `textTertiary`,
/// centred on the right.
///
/// A row that can't be used yet keeps the same layout, its name in
/// `textSecondary`: the line under it says why.
struct SettingsRow<Trailing: View>: View {
    private let title: Text
    private let subtitle: Text?
    private let trailing: Trailing
    @Environment(\.isEnabled) private var isEnabled

    init(_ title: Text, subtitle: Text? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
    }

    var body: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: 3) {
                title
                    .font(.bodyRegular)
                    .foregroundStyle(isEnabled ? Palette.textPrimary : Palette.textSecondary)
                if let subtitle {
                    subtitle
                        .font(.brandFootnote)
                        .foregroundStyle(Palette.textSecondary)
                }
            }
            Spacer(minLength: 0)
            // The value is short and must stay whole: the name and the line
            // under it wrap instead.
            trailing.layoutPriority(1)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

extension SettingsRow where Trailing == EmptyView {
    init(_ title: Text, subtitle: Text? = nil) {
        self.init(title, subtitle: subtitle) { EmptyView() }
    }
}

/// What an option is set to, on the right of its row.
struct SettingsValue: View {
    private let text: Text

    init(_ text: Text) { self.text = text }
    init(verbatim value: String) { self.text = Text(verbatim: value) }

    var body: some View {
        text
            .font(.bodyRegular)
            .foregroundStyle(Palette.textSecondary)
            .lineLimit(1)
            .contentTransition(.numericText())
    }
}

/// The small symbol closing a row: `chevron.right` opens something,
/// `arrow.up.right` leaves the app, `lock.fill` runs the lock test.
struct SettingsAccessory: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(.footnote, weight: .semibold))
            .foregroundStyle(Palette.textTertiary)
            .accessibilityHidden(true)
    }
}

/// "Pro" on a row whose option needs Hydravia Pro.
struct SettingsProBadge: View {
    var body: some View {
        Label { Text(verbatim: "Pro") } icon: { Image(systemName: "lock.fill") }
            .font(.brand(.bold, size: 12, relativeTo: .caption))
            .labelStyle(.titleAndIcon)
            .foregroundStyle(Palette.primaryDark)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Palette.backgroundElement, in: .capsule)
    }
}
