import FamilyControls
import HydraviaCore
import SwiftUI
import UIKit

/// Settings › Screen Time: the permission, then the apps the lock covers.
struct ScreenTimeSection: View {
    @Environment(BlockerService.self) private var blocker
    @Environment(\.openURL) private var openURL
    @State private var isPicking = false
    @State private var showsDenied = false
    @State private var showsTrialStarted = false

    var body: some View {
        Section {
            // Same shape as the notifications switch: it shows the real
            // permission, and flipping it asks iOS (or revokes).
            Toggle(isOn: accessBinding) {
                SettingsRow(Text(.settingsAppBlocking),
                            subtitle: blocker.authorization == .granted ? nil : Text(.settingsPermissionNeeded))
            }
            .tint(Palette.accentCyan)

            if blocker.authorization == .granted {
                Button {
                    isPicking = true
                } label: {
                    SettingsRow(Text(.settingsBlockedApps), subtitle: selectionStatus) {
                        HStack(spacing: Spacing.sm) {
                            SettingsValue(blocker.selectionCount == 0 ? Text(.settingsChooseApps)
                                                                      : Text(verbatim: selectionSummary))
                            SettingsAccessory(systemName: "chevron.right")
                        }
                    }
                }

                // Several apps picked on the free plan: say which one the
                // lock really covers.
                if let app = blocker.freePlanLockedApp {
                    SettingsRow(Text(.blockerFreeLockedApp)) {
                        Label(app)
                            .labelStyle(.titleAndIcon)
                            .font(.bodyRegular)
                            .foregroundStyle(Palette.textSecondary)
                            .lineLimit(1)
                    }
                }
            }

            trialRow
        } header: {
            // The other headers' strings are uppercase already; this one is
            // shared with a sentence-case label.
            Text(.settingsScreenTime).textCase(.uppercase)
        } footer: {
            if blocker.authorization == .granted && !blocker.isPro {
                Text(.settingsBlockedAppsFreeFooter)
            }
        }
        .blockedAppsPicker(isPresented: $isPicking)
        .alert(Text(.settingsTryLockStartedTitle), isPresented: $showsTrialStarted) {
            Button(role: .cancel) {} label: { Text(.commonOk) }
        } message: {
            Text(.settingsTryLockStartedBody)
        }
        .alert(Text(.settingsBlockerDeniedTitle), isPresented: $showsDenied) {
            Button(role: .cancel) {} label: { Text(.commonOk) }
        } message: {
            Text(.settingsBlockerDeniedBody)
        }
    }

    /// "Try the lock now": the shield for a minute, right away, so anyone
    /// (App Review included) can see the whole chain without waiting for a
    /// reminder. Tapped again while it runs, it stops the test.
    private var trialRow: some View {
        let availability = blocker.trialAvailability
        let isRunning = blocker.trialUntil != nil
        return Button {
            if isRunning {
                blocker.endTrial()
            } else {
                blocker.startTrial()
                showsTrialStarted = blocker.trialUntil != nil
            }
        } label: {
            SettingsRow(Text(.settingsTryLock), subtitle: trialStatus(availability, isRunning: isRunning)) {
                SettingsAccessory(systemName: isRunning ? "stop.circle.fill" : "lock.fill")
            }
        }
        .disabled(availability != .available && !isRunning)
    }

    /// Under "Blocked apps": nothing picked yet, or what the plan does with
    /// the pick.
    private var selectionStatus: Text? {
        if blocker.selectionCount == 0 { return Text(.settingsNoAppsSelected) }
        if blocker.needsAppChoice { return Text(.blockerFreeLimitTitle) }
        if blocker.freePlanLockedApp != nil { return Text(.blockerFreeOneLocked) }
        if blocker.needsSmallerSelection { return Text(.blockerTooManyTitle) }
        return nil
    }

    /// Under "Try the lock now": what it does, or what it still needs.
    private func trialStatus(_ availability: LockTrial.Availability, isRunning: Bool) -> Text {
        if isRunning { return Text(.settingsTryLockActive) }
        switch availability {
        case .available: return Text(.settingsTryLockHint)
        case .needsAccess: return Text(.settingsTryLockNeedsAccess)
        case .needsApps: return Text(.settingsTryLockNeedsApps)
        case .needsOneApp: return Text(.settingsTryLockNeedsOneApp)
        }
    }

    /// "13 categories", "92 apps", "2 categories, 4 apps and 1 website":
    /// a category is one line in the picker however many apps it holds, so
    /// a single total would read as a number of apps.
    private var selectionSummary: String {
        let size = blocker.selectionSize
        var parts: [String] = []
        if size.categories > 0 { parts.append(String(localized: .blockerCountCategories(size.categories))) }
        if size.apps > 0 { parts.append(String(localized: .blockerCountApps(size.apps))) }
        if size.webDomains > 0 { parts.append(String(localized: .blockerCountSites(size.webDomains))) }
        return parts.formatted(.list(type: .and))
    }

    private var accessBinding: Binding<Bool> {
        Binding {
            blocker.authorization == .granted
        } set: { wantsOn in
            if wantsOn {
                access()
            } else {
                Task { await blocker.revokeAuthorization() }
            }
        }
    }

    /// Asks for Screen Time access (Face ID / passcode prompt).
    private func access() {
        switch blocker.authorization {
        case .notDetermined:
            Task {
                // Only a real refusal gets the alert, not a cancelled prompt.
                await blocker.requestAuthorization()
                showsDenied = blocker.authorization == .denied
            }
        case .granted:
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        case .denied:
            showsDenied = true
        }
    }
}
