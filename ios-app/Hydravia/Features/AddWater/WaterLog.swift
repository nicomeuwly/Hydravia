import HydraviaCore
import HydraviaData

/// Water logged by hand, from the home screen's quick add or the add sheet:
/// the entry, plus what drinking means for the reminder.
enum WaterLog {
    @discardableResult
    static func addManual(
        _ ml: Int,
        window: ActiveWindow,
        hydration: HydrationStore,
        router: AppRouter,
        blocker: BlockerService,
        reminders: ReminderService?
    ) throws -> WaterEntry {
        let entry = try hydration.add(ml, source: .manual)
        // Drinking answers the reminder and lifts the shield, whatever the
        // amount, just like the ritual (`PourUnlock`). A shield still up
        // (the glass predates it) keeps the ritual card lit.
        blocker.answer(pourAt: entry.createdAt, window: window)
        router.reminderFired = blocker.isShieldUp
        router.lastManualAdd = AppRouter.ManualAdd(entry: entry, ml: ml)
        Task { await reminders?.clearDeliveredReminders() }
        return entry
    }
}
