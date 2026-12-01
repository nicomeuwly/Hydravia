import HydraviaCore
import HydraviaData
import SwiftUI

/// The watch's screen, in three vertical pages: today's water filling the
/// screen like a glass, then (with Pro) the amount to add, chosen with the
/// Digital Crown or a slide, and the last seven days.
struct TodayView: View {
    @Environment(WatchModel.self) private var model
    @State private var page = Page.glass

    enum Page: Hashable { case glass, pour, week }

    var body: some View {
        NavigationStack {
            // Re-evaluated every minute: midnight resets the count and the
            // reminder line moves on.
            TimelineView(.everyMinute) { context in
                // Before the iPhone's first numbers, the goal would be a
                // made-up one: only the way to set things up.
                if model.hasSnapshot {
                    TabView(selection: $page) {
                        GlassPage(local: model.local, now: context.date, isActive: page == .glass)
                            .tag(Page.glass)
                        pourPage(now: context.date)
                            .tag(Page.pour)
                        WeekPage(local: model.local, now: context.date, isActive: page == .week)
                            .tag(Page.week)
                    }
                    .tabViewStyle(.verticalPage)
                } else {
                    ScrollView {
                        Note(icon: "iphone", title: Text(.watchSetupTitle), detail: Text(.watchSetupBody))
                            .padding(.top, 8)
                    }
                }
            }
            .navigationTitle(Text(verbatim: "Hydravia"))
            .containerBackground(WatchPalette.background, for: .navigation)
        }
    }

    @ViewBuilder
    private func pourPage(now: Date) -> some View {
        if model.hasPro {
            PourPage(local: model.local, now: now, favoritesMl: model.favoritesMl, isActive: page == .pour) { ml in
                // Counted at once; the glass page, already built, springs
                // its water up while it slides into view.
                model.pour(ml)
                withAnimation(.snappy) { page = .glass }
            }
        } else {
            ScrollView {
                Note(icon: "lock.fill", title: Text(.watchProTitle), detail: Text(.watchProBody))
                    .padding(.top, 8)
                    .padding(.horizontal, 4)
            }
        }
    }
}

/// Today's water, the screen filled to match, with the next reminder.
private struct GlassPage: View {
    let local: WatchLocalState
    let now: Date
    let isActive: Bool

    var body: some View {
        let consumed = local.todayMl(at: now)
        let goal = local.state.goalMl
        let units = local.state.unitSystem
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Amount(ml: consumed, units: units, size: 52)
            Text(.watchGoalOf(units.volume(ml: goal)))
                .font(.brand(.semiBold, size: 15, relativeTo: .headline))
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            StatusLine(local: local, now: now)
        }
        .padding(.horizontal, 6)
        .padding(.bottom, 4)
        .shadow(color: WatchPalette.waterDeep.opacity(0.6), radius: 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Water(level: Water.level(progress: local.progress(at: now)),
                  bubbles: local.isGoalReached(at: now), isActive: isActive)
                .ignoresSafeArea()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(.watchProgressLabel(units.volume(ml: consumed), units.volume(ml: goal))))
    }
}

/// An amount, its number big and its unit small, kept on one line whatever
/// its length: the number shrinks before it would run off the screen.
struct Amount: View {
    let ml: Int
    let units: UnitSystem
    let size: CGFloat
    var sign = ""

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(verbatim: sign + units.volumeNumber(ml: ml))
                .font(.brand(.bold, size: size, relativeTo: .largeTitle))
                .monospacedDigit()
                .contentTransition(.numericText(value: units.displayVolume(ml: ml)))
            Text(verbatim: units.volumeSymbol)
                .font(.brand(.semiBold, size: size * 0.36, relativeTo: .headline))
                .foregroundStyle(.white.opacity(0.85))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .foregroundStyle(.white)
        .animation(.snappy, value: ml)
    }
}

/// When the iPhone sends the next reminder, or that today's are done.
private struct StatusLine: View {
    let local: WatchLocalState
    let now: Date

    var body: some View {
        if let text {
            Label {
                text
            } icon: {
                Image(systemName: local.isGoalReached(at: now) ? "checkmark.circle.fill" : "bell.fill")
            }
            .labelStyle(.titleAndIcon)
            .font(.brand(.semiBold, size: 13, relativeTo: .footnote))
            .foregroundStyle(.white)
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
        }
    }

    private var text: Text? {
        guard local.snapshot != nil else { return nil }
        let reached = local.isGoalReached(at: now)
        guard local.state.remindersOn else { return reached ? Text(.watchGoalReached) : nil }
        if reached { return Text(.watchGoalReachedPaused) }
        guard let next = local.nextReminder(after: now) else { return nil }
        let time = next.formatted(date: .omitted, time: .shortened)
        return Calendar.autoupdatingCurrent.isDate(next, inSameDayAs: now)
            ? Text(.watchNextReminder(time))
            : Text(.watchNextReminderTomorrow(time))
    }
}

/// Why there's nothing to tap: no iPhone data yet, or no Pro.
struct Note: View {
    let icon: String
    let title: Text
    let detail: Text

    var body: some View {
        VStack(spacing: 4) {
            Label { title } icon: { Image(systemName: icon) }
                .font(.brand(.bold, size: 15, relativeTo: .headline))
            detail
                .font(.brand(.regular, size: 13, relativeTo: .footnote))
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(.white.opacity(0.08), in: .rect(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TodayView().environment(WatchModel.shared)
}
