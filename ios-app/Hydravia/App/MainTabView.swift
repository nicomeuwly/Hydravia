import SwiftUI

/// The three tabs, on the system Liquid Glass tab bar. Over the home screen's
/// water the bar refracts the waves passing under it — the floating-island
/// look the Expo app built by hand, now native.
struct MainTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.tab) {
            Tab(value: AppRouter.Tab.home) {
                HomeView()
                    // The bar's tint below is for the bar alone: alerts take
                    // it too, and cyan on their light grey buttons can't be
                    // read (1.9:1; 7:1 with the dark blue).
                    .tint(Palette.primaryDark)
            } label: {
                Label { Text(.tabsHome) } icon: { Image(systemName: "drop.fill") }
            }

            Tab(value: AppRouter.Tab.history) {
                HistoryView()
            } label: {
                Label { Text(.tabsHistory) } icon: { Image(systemName: "chart.bar.fill") }
            }

            Tab(value: AppRouter.Tab.settings) {
                SettingsView()
                    .tint(Palette.primaryDark)
            } label: {
                Label { Text(.tabsSettings) } icon: { Image(systemName: "gearshape.fill") }
            }
        }
        // Cyan over the home screen's water, where the bar turns dark and a
        // dark tint disappears; a darker blue on the light screens, where
        // cyan is too faint (contrast).
        .tint(router.tab == .home ? Palette.accentCyan : Palette.secondaryBlue)
        .sensoryFeedback(.selection, trigger: router.tab)
        // On Home the bar always floats over the dark water, but the glass
        // guesses its scheme from what's behind it and sometimes stays light
        // (seen on device): dark icons on dark water. SwiftUI's
        // toolbarColorScheme sticks to every tab and greys the bar on the
        // light screens, so the system bar's style is set directly instead.
        .task { await TabBarStyle.apply(dark: router.tab == .home) }
        .onChange(of: router.tab) { _, tab in
            Task { await TabBarStyle.apply(dark: tab == .home) }
        }
        .sheet(item: $router.sheet, onDismiss: router.sheetDidDismiss) { sheet in
            switch sheet {
            case .addWater: AddWaterSheet()
            case .paywall:
                PaywallView(source: .app) { router.sheet = nil }
                    .presentationDetents([.large])
            }
        }
        .fullScreenCover(isPresented: $router.isUnlockPresented) {
            UnlockView()
        }
        // A reminder tapped on cold launch (or while onboarding) is waiting.
        .task { router.consumeReminderUnlockRequest() }
        .onChange(of: router.unlockRequestedByReminder) { _, requested in
            if requested { router.consumeReminderUnlockRequest() }
        }
    }
}

/// Dark on Home, light elsewhere, on the system views that draw the tab bar.
private enum TabBarStyle {
    static func apply(dark: Bool) async {
        // The bar may not exist yet on the very first frame, and the
        // zero-height UITabBar can be there before the platter on screen:
        // wait for a bar with a size, or take what there is on the last try.
        let tries = 10
        for attempt in 1...tries {
            let bars = barViews()
            if bars.contains(where: { !$0.bounds.isEmpty }) || (attempt == tries && !bars.isEmpty) {
                // The bar alone isn't enough: its glass platter picks its own
                // look from what's behind it, so the style goes down the
                // subtree too (the platter and the item views) — and up to
                // the containers that hold nothing but the bar: with Liquid
                // Glass set between Clear and Tinted, the platter stayed light
                // on device even with its own style dark.
                // Light, not automatic, off Home: left to guess, the glass
                // kept Home's dark look on the light screens. The UI is
                // light-only anyway.
                let style: UIUserInterfaceStyle = dark ? .dark : .light
                for (bar, windowArea) in bars.map({ ($0, area(of: $0.window)) }) {
                    for container in barOnlyContainers(of: bar, windowArea: windowArea) {
                        container.overrideUserInterfaceStyle = style
                    }
                    setStyle(style, on: bar, depth: 0)
                    // The glass samples what's behind it only when that
                    // moves: on a still light screen it kept Home's dark
                    // look. Hiding and showing the bar in the same frame
                    // makes it sample again. A bar the system hid stays hidden.
                    if !bar.isHidden {
                        bar.isHidden = true
                        bar.isHidden = false
                    }
                }
                return
            }
            guard attempt < tries, (try? await Task.sleep(for: .milliseconds(50))) != nil else { return }
        }
    }

    /// Every view that draws a tab bar. Since iOS 26 the bar on screen is
    /// not the `UITabBar` itself but a floating glass platter laid over the
    /// tabs, beside it in the hierarchy (seen on iOS 27: a
    /// `_UITabBarExpansionPlatterContainer`, with the `UITabBar` left in a
    /// zero-height group): styling the `UITabBar` alone left the visible bar
    /// light. Private classes, matched by name, so the search keeps finding
    /// them if UIKit moves them around; a match is never one that covers
    /// most of the window (the tabs' content stays untouched).
    private static func barViews() -> [UIView] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .flatMap { window in
                var found: [UIView] = []
                collect(in: window, windowArea: area(of: window), into: &found)
                return found
            }
    }

    private static func collect(in view: UIView, windowArea: CGFloat, into found: inout [UIView]) {
        if view is UITabBar || String(describing: type(of: view)).contains("TabBar"),
           area(of: view) < windowArea / 2 {
            found.append(view)
            return
        }
        for subview in view.subviews { collect(in: subview, windowArea: windowArea, into: &found) }
    }

    /// The bar's ancestors that contain only it (UIKit wraps the bar in a
    /// couple of private views); stops at the first one that also holds the
    /// tab's content, or covers most of the window, so the screens
    /// themselves are never touched.
    private static func barOnlyContainers(of bar: UIView, windowArea: CGFloat) -> [UIView] {
        var containers: [UIView] = []
        var child: UIView = bar
        while let parent = child.superview, parent.subviews.count == 1, containers.count < 3,
              area(of: parent) < windowArea / 2 {
            containers.append(parent)
            child = parent
        }
        return containers
    }

    private static func area(of view: UIView?) -> CGFloat {
        guard let view else { return .infinity }
        return view.bounds.width * view.bounds.height
    }

    private static func setStyle(_ style: UIUserInterfaceStyle, on view: UIView, depth: Int) {
        view.overrideUserInterfaceStyle = style
        guard depth < 4 else { return }
        for subview in view.subviews { setStyle(style, on: subview, depth: depth + 1) }
    }
}

#if DEBUG
#Preview {
    MainTabView().injecting(AppDependencies.preview())
}
#endif
