import Foundation

/// What the watch's week page sums up from the last seven days, today last.
public struct WeekSummary: Equatable, Sendable {
    /// Days that reached the goal, today included once it has.
    public let goalDays: Int
    /// The mean of the days before today that have any water: today is still
    /// running, and an empty day is most likely a day the app wasn't used.
    /// Nil when there is none.
    public let averageMl: Int?

    public init(days: [DayTotal], goalMl: Int) {
        goalDays = goalMl > 0 ? days.filter { $0.totalMl >= goalMl }.count : 0
        let past = days.dropLast().map(\.totalMl).filter { $0 > 0 }
        averageMl = past.isEmpty ? nil : Int((Double(past.reduce(0, +)) / Double(past.count)).rounded())
    }
}
