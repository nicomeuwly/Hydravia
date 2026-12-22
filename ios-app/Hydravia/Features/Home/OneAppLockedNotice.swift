import SwiftUI

/// "Free plan: only 1 app locked", a slim line above the ritual card. Tapping
/// it offers to pick that app or to go Pro; it leaves once one app is picked.
struct OneAppLockedNotice: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Palette.primaryDark)
                    .accessibilityHidden(true)
                Text(.homeOneAppLocked)
                    .foregroundStyle(Palette.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .foregroundStyle(Palette.textTertiary)
                    .accessibilityHidden(true)
            }
            .font(.brand(.semiBold, size: 13.5, relativeTo: .subheadline))
            .padding(.horizontal, 18)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: 44)
            .glassCard(radius: Radius.md, legibility: 0.82)
        }
        .buttonStyle(.pressable)
    }
}

#if DEBUG
#Preview {
    OneAppLockedNotice {}
        .padding()
        .background(Palette.background)
}
#endif
