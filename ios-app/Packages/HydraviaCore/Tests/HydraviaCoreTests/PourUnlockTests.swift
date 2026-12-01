import Foundation
import Testing
@testable import HydraviaCore

@Suite("PourUnlock")
struct PourUnlockTests {
    private let wake = Date(timeIntervalSince1970: 1_800_000_000)
    private func at(_ minutes: Double) -> Date { wake.addingTimeInterval(minutes * 60) }

    @Test func theRecordedMomentDecides() {
        // Drunk at 08:00, the lock turned on at 14:00 (+6 h): that glass
        // doesn't answer it, though it's after wake.
        #expect(!PourUnlock.lifts(drinkAt: at(60), shieldRaisedAt: at(360), now: at(365), wake: wake,
                                  lastBreakEnd: nil, trialUntil: nil))
        #expect(PourUnlock.lifts(drinkAt: at(362), shieldRaisedAt: at(360), now: at(365), wake: wake,
                                 lastBreakEnd: nil, trialUntil: nil))
    }

    @Test func withoutARecordedMomentAGlassAfterTheBreakLiftsIt() {
        // The break ran out at +90 min, the shield went up then.
        #expect(PourUnlock.lifts(drinkAt: at(95), shieldRaisedAt: nil, now: at(96), wake: wake, lastBreakEnd: at(90), trialUntil: nil))
    }

    @Test func aGlassBeforeTheShieldRoseDoesNot() {
        // Drunk at +60, during the break: it answered the earlier reminder.
        #expect(!PourUnlock.lifts(drinkAt: at(60), shieldRaisedAt: nil, now: at(96), wake: wake, lastBreakEnd: at(90), trialUntil: nil))
    }

    @Test func withNoBreakYetTheShieldRoseAtWake() {
        #expect(PourUnlock.lifts(drinkAt: at(5), shieldRaisedAt: nil, now: at(10), wake: wake, lastBreakEnd: nil, trialUntil: nil))
        // Yesterday's glass, or one before wake, doesn't count.
        #expect(!PourUnlock.lifts(drinkAt: at(-30), shieldRaisedAt: nil, now: at(10), wake: wake, lastBreakEnd: nil, trialUntil: nil))
        // A break that ended yesterday doesn't move today's start.
        #expect(PourUnlock.lifts(drinkAt: at(5), shieldRaisedAt: nil, now: at(10), wake: wake, lastBreakEnd: at(-600), trialUntil: nil))
    }

    @Test func duringTheTrialOnlyAGlassSinceItStartedLiftsIt() {
        let trialUntil = at(100.5) // started at +99.5
        #expect(PourUnlock.lifts(drinkAt: at(100), shieldRaisedAt: nil, now: at(100.2), wake: wake, lastBreakEnd: nil, trialUntil: trialUntil))
        #expect(!PourUnlock.lifts(drinkAt: at(99), shieldRaisedAt: nil, now: at(100.2), wake: wake, lastBreakEnd: nil, trialUntil: trialUntil))
    }
}
