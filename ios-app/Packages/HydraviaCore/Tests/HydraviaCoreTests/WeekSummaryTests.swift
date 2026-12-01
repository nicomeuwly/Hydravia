import HydraviaCore
import Testing

@Suite("Week summary")
struct WeekSummaryTests {
    private func week(_ totals: [Int]) -> [DayTotal] {
        let today = LocalDay(year: 2026, month: 12, day: 1)
        return totals.enumerated().map { index, ml in
            DayTotal(day: today.adding(days: index - totals.count + 1), totalMl: ml)
        }
    }

    @Test func averagesThePastDaysWithWater() {
        let summary = WeekSummary(days: week([0, 1800, 2200, 0, 2000, 1000, 500]), goalMl: 2000)
        // 1800, 2200, 2000 and 1000: today's 500 and the empty days don't count.
        #expect(summary.averageMl == 1750)
        #expect(summary.goalDays == 2)
    }

    @Test func todayCountsAsAGoalDayOnceReached() {
        #expect(WeekSummary(days: week([0, 0, 0, 0, 0, 0, 2100]), goalMl: 2000).goalDays == 1)
    }

    @Test func noPastWaterHasNoAverage() {
        #expect(WeekSummary(days: week([0, 0, 0, 0, 0, 0, 700]), goalMl: 2000).averageMl == nil)
        #expect(WeekSummary(days: [], goalMl: 2000) == WeekSummary(days: week([0]), goalMl: 2000))
    }
}
