import HydraviaCore
import HydraviaData
import SwiftUI

/// The last seven days: one bar a day against the goal line, then the daily
/// average, the days that reached the goal and the streak.
struct WeekPage: View {
    let local: WatchLocalState
    let now: Date
    let isActive: Bool

    var body: some View {
        let days = local.week(at: now)
        let goal = local.state.goalMl
        let units = local.state.unitSystem
        let summary = WeekSummary(days: days, goalMl: goal)
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(.watchWeekTitle)
                    .font(.brand(.semiBold, size: 13, relativeTo: .footnote))
                    .foregroundStyle(.secondary)
                WeekBars(days: days, goalMl: goal, units: units, isActive: isActive)
                    .frame(height: 84)
                VStack(spacing: 4) {
                    StatRow(label: Text(.watchWeekAverage),
                            value: Text(verbatim: summary.averageMl.map { units.volume(ml: $0) } ?? "–"))
                    StatRow(label: Text(.watchWeekGoals),
                            value: Text(verbatim: "\(summary.goalDays)/\(days.count)"))
                    StatRow(label: Text(.watchStreak),
                            value: Text(.watchStreakValue(local.streak(at: now))))
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

/// Seven bars, today last and brightest, growing in when the page shows.
private struct WeekBars: View {
    let days: [DayTotal]
    let goalMl: Int
    let units: UnitSystem
    let isActive: Bool

    @State private var grown = false

    var body: some View {
        // The goal line near the top, unless a day went further: then that
        // day reaches the top.
        let top = Double(max(goalMl * 23 / 20, days.map(\.totalMl).max() ?? 0, 1))
        VStack(spacing: 3) {
            GeometryReader { proxy in
                let height = proxy.size.height
                ZStack(alignment: .topLeading) {
                    HStack(alignment: .bottom, spacing: 5) {
                        ForEach(Array(days.enumerated()), id: \.element.day) { index, day in
                            bar(day, isToday: index == days.count - 1,
                                height: height * Double(day.totalMl) / top, index: index)
                        }
                    }
                    .frame(width: proxy.size.width, height: height, alignment: .bottom)
                    goalLine(width: proxy.size.width, y: height * (1 - Double(goalMl) / top))
                }
            }
            HStack(spacing: 5) {
                ForEach(Array(days.enumerated()), id: \.element.day) { index, day in
                    let isToday = index == days.count - 1
                    Text(verbatim: weekday(day))
                        .font(.brand(isToday ? .bold : .semiBold, size: 11, relativeTo: .caption2))
                        .foregroundStyle(isToday ? .white : .secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        }
        .onAppear { if isActive { grown = true } }
        .onChange(of: isActive) { _, active in if active { grown = true } }
        .accessibilityElement(children: .contain)
    }

    private func bar(_ day: DayTotal, isToday: Bool, height: CGFloat, index: Int) -> some View {
        let reached = goalMl > 0 && day.totalMl >= goalMl
        return Capsule()
            .fill(reached ? AnyShapeStyle(LinearGradient(colors: [WatchPalette.foam, WatchPalette.secondaryBlue],
                                                         startPoint: .top, endPoint: .bottom))
                          : AnyShapeStyle(WatchPalette.secondaryBlue.opacity(isToday ? 1 : 0.7)))
            .overlay { if isToday { Capsule().stroke(.white.opacity(0.9), lineWidth: 1) } }
            // A day without water keeps a dot, so the week reads as seven.
            .frame(height: grown ? max(height, 4) : 4)
            .frame(maxWidth: .infinity)
            .animation(.spring(duration: 0.7, bounce: 0.25).delay(Double(index) * 0.05), value: grown)
            // Today's bar rises with a glass added while the page shows.
            .animation(.snappy, value: day.totalMl)
            .accessibilityLabel(Text(verbatim: dayName(day)))
            .accessibilityValue(Text(verbatim: reached
                ? "\(units.volume(ml: day.totalMl)), \(String(localized: .watchGoalReached))"
                : units.volume(ml: day.totalMl)))
    }

    private func goalLine(width: CGFloat, y: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: width, y: y))
        }
        .stroke(WatchPalette.foam.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
        .accessibilityHidden(true)
    }

    private func weekday(_ day: DayTotal) -> String {
        date(day)?.formatted(.dateTime.weekday(.narrow)) ?? ""
    }

    private func dayName(_ day: DayTotal) -> String {
        date(day)?.formatted(.dateTime.weekday(.wide)) ?? ""
    }

    private func date(_ day: DayTotal) -> Date? {
        day.day.startDate(in: .autoupdatingCurrent)
    }
}

private struct StatRow: View {
    let label: Text
    let value: Text

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            label
                .font(.brand(.regular, size: 13, relativeTo: .footnote))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            value
                .font(.brand(.bold, size: 15, relativeTo: .body))
                .monospacedDigit()
                .lineLimit(1)
                .layoutPriority(1)
        }
        .accessibilityElement(children: .combine)
    }
}
