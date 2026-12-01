import HydraviaCore
import HydraviaData
import SwiftUI

/// The ritual — the product's differentiator. Full screen, dark (the contrast
/// IS the ritual), no way out but drinking:
/// one question ("how thirsty?", on a slider) → a computed dose → "I drank it", and the
/// water visibly rises behind the confirmation before the phone is released.
struct UnlockView: View {
    @Environment(HydrationStore.self) private var hydration
    @Environment(SettingsStore.self) private var settings
    @Environment(AppRouter.self) private var router
    @Environment(\.reminders) private var reminders
    @Environment(BlockerService.self) private var blocker
    @Environment(StoreService.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Stage { case question, dose, poured }

    @State private var stage = Stage.question
    @State private var feeling = Feeling.fine
    @State private var dose = 0
    @State private var shownDose = 0
    /// The user moved the dose with − / +: the weather landing late must
    /// not overwrite their choice.
    @State private var doseAdjusted = false
    @State private var temperature: Double?
    @State private var physics = WaterPhysics()
    @State private var saveFailures = 0
    @State private var checkBounce = 0
    /// The scroll area's height, once measured (nil on the first frame).
    @State private var viewportHeight: CGFloat?
    @AccessibilityFocusState private var stageFocused: Bool

    /// After this many failed writes the phone is released anyway: a ritual
    /// with no way out must never become a trap because of a storage error.
    private static let maxSaveFailures = 2

    private var level: Double {
        max(0.06, HydrationGoal.progress(consumedMl: hydration.todayTotalMl, goalMl: settings.dailyGoalMl))
    }

    var body: some View {
        ZStack {
            Palette.waterDeep.ignoresSafeArea()

            LiveWater(physics: physics, isActive: scenePhase == .active)
                .ignoresSafeArea()

            // Night over the water: the ritual reads as a different place.
            Palette.nightOverlay.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.top, Spacing.lg)

                // Scrolls only when it must (AX text sizes on small phones).
                ScrollView {
                    ZStack {
                        switch stage {
                        case .question: questionStage.transition(.stageChange)
                        case .dose: doseStage.transition(.stageChange)
                        case .poured: pouredStage.transition(.stageChange)
                        }
                    }
                    // Fills the screen normally; taller content scrolls.
                    .frame(minHeight: viewportHeight ?? 0)
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewportHeight = $0 }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, 26)
            .padding(.bottom, Spacing.xxl)
            .readableWidth()
            .animation(Motion.slow, value: stage)

        }
        .preferredColorScheme(.dark)
        .onAppear { physics.setLevel(level, splash: false) }
        .onChange(of: level) { old, new in
            physics.setLevel(new, splash: new > old && !reduceMotion)
        }
        // The weather tunes the dose with Pro only: on the free plan the
        // location is never read and nothing is fetched.
        .task(id: store.hasPro) {
            guard Dose.adjustsForWeather(hasPro: store.hasPro) else {
                temperature = nil
                return
            }
            temperature = await WeatherService.shared.currentTemperature()
        }
        .onChange(of: temperature) {
            // The weather can land after the answer: keep the dose honest.
            guard stage == .dose, !doseAdjusted else { return }
            let updated = computeDose(for: feeling)
            if updated != dose {
                dose = updated
                withAnimation(Motion.count) { shownDose = updated }
            }
        }
        .onChange(of: stage) { _, new in
            stageFocused = true
            if new == .poured {
                checkBounce += 1
                AccessibilityNotification.Announcement(String(localized: .unlockPouredSub)).post()
            }
        }
        // Tied to the view: cancelled if the ritual closes another way, so it
        // can never dismiss a ritual presented after this one.
        .task(id: stage) {
            guard stage == .poured else { return }
            try? await Task.sleep(for: .milliseconds(1600))
            guard !Task.isCancelled else { return }
            router.isUnlockPresented = false
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 6) {
            Label {
                Text(.unlockLocked)
            } icon: {
                Image(systemName: "lock.fill").font(.system(.caption2, weight: .bold))
            }
            .font(.brand(.bold, size: 13, relativeTo: .caption))
            .kerning(1.5)
            .foregroundStyle(.white.opacity(0.78))

            Text(.unlockLockedSub)
                .font(.brandFootnote)
                .foregroundStyle(.white.opacity(0.75))
        }
        .multilineTextAlignment(.center)
    }

    // MARK: Stages

    private var questionStage: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()
            Text(.unlockQuestion)
                .font(.brand(.bold, size: 32, relativeTo: .largeTitle))
                .kerning(-0.6)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($stageFocused)
            Spacer()

            // Below this height the full column would push the buttons out
            // of sight.
            ThirstSlider(feeling: $feeling, isCompact: (viewportHeight ?? .infinity) < 660)

            Text(.unlockSlideHint)
                .font(.brand(.medium, size: 14, relativeTo: .footnote))
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .accessibilityHidden(true) // VoiceOver adjusts the slider instead

            if let temperature {
                Label {
                    Text(.unlockTemperature(settings.unitSystem.temperature(celsius: temperature)))
                } icon: {
                    Image(systemName: "sun.max.fill")
                }
                .font(.brand(.medium, size: 14, relativeTo: .footnote))
                .foregroundStyle(Palette.sunlight)
                .transition(.opacity)
            }
            Spacer(minLength: Spacing.sm)

            VStack(spacing: Spacing.xs) {
                Button(action: confirmThirst) { Text(.commonContinue) }
                    .buttonStyle(.primaryLight)
                notNowButton
            }
        }
        .animation(Motion.base, value: temperature != nil)
    }

    private var doseStage: some View {
        VStack(spacing: Spacing.md) {
            Spacer()
            Text(.unlockDoseLabel)
                .font(.eyebrow)
                .kerning(1.8)
                .foregroundStyle(.white.opacity(0.75))

            // The suggested dose, which the user can move: they drink what
            // they drink, and any amount unlocks.
            HStack(spacing: Spacing.sm) {
                doseButton("minus", steps: -1, label: .commonDecrease)
                    .disabled(dose <= doseRange.lowerBound)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(verbatim: settings.unitSystem.volumeNumber(ml: shownDose))
                        .font(.brand(.bold, size: 96, relativeTo: .largeTitle))
                        .kerning(-4)
                        .foregroundStyle(.white)
                        .contentTransition(.numericText(value: Double(shownDose)))
                    Text(verbatim: settings.unitSystem.volumeSymbol)
                        .font(.brand(.regular, size: 30, relativeTo: .title))
                        .foregroundStyle(.white.opacity(0.78))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(maxWidth: .infinity)
                // The final dose, not the count-up frame VoiceOver happens to catch.
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(.unlockDoseLabel))
                .accessibilityValue(Text(verbatim: settings.unitSystem.volume(ml: dose)))
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: adjustDose(1)
                    case .decrement: adjustDose(-1)
                    @unknown default: break
                    }
                }
                .accessibilityFocused($stageFocused)
                doseButton("plus", steps: 1, label: .commonIncrease)
                    .disabled(dose >= doseRange.upperBound)
            }
            .sensoryFeedback(.selection, trigger: dose) { _, _ in doseAdjusted }

            if saveFailures > 0 {
                Label { Text(.unlockSaveFailed) } icon: { Image(systemName: "exclamationmark.triangle.fill") }
                    .font(.brandFootnote)
                    .foregroundStyle(Palette.amber)
                    .transition(.opacity)
            }

            // "Just what you need": no longer true once the user moved it.
            Text(.unlockDoseSub)
                .font(.brand(.regular, size: 15, relativeTo: .body))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.75))
                .frame(maxWidth: 260)
                .opacity(doseAdjusted ? 0 : 1)
                .accessibilityHidden(doseAdjusted)
                .animation(Motion.base, value: doseAdjusted)
            Spacer()

            VStack(spacing: Spacing.xs) {
                Button(action: drink) {
                    Label {
                        Text(.unlockDrank)
                    } icon: {
                        Image(systemName: "lock.open.fill")
                    }
                }
                .buttonStyle(.primaryLight)
                notNowButton
            }
        }
        .task {
            // The dose counts up from zero — the number lands, it doesn't appear.
            shownDose = 0
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.8)) { shownDose = dose }
        }
    }

    private func doseButton(_ symbol: String, steps: Int, label: LocalizedStringResource) -> some View {
        Button { adjustDose(steps) } label: {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .glassEffect(.clear.tint(.white.opacity(0.16)), in: .circle)
                .opacity(isEnabledFor(steps) ? 1 : 0.35)
        }
        .buttonStyle(PressableStyle(scale: 0.9))
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(Text(label))
    }

    private func isEnabledFor(_ steps: Int) -> Bool {
        steps < 0 ? dose > doseRange.lowerBound : dose < doseRange.upperBound
    }

    private var pouredStage: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 76, height: 76)
                .glassEffect(.clear.tint(.white.opacity(0.16)), in: .circle)
                .symbolEffect(.bounce, value: checkBounce)
                .accessibilityHidden(true)

            Text(verbatim: "+\(settings.unitSystem.volume(ml: dose))")
                .font(.brand(.bold, size: 44, relativeTo: .largeTitle))
                .kerning(-1.5)
                .foregroundStyle(.white)

            Text(.unlockPouredSub)
                .font(.brand(.regular, size: 15, relativeTo: .body))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.78))
        }
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityFocused($stageFocused)
    }

    /// Leaves without logging anything. Nothing is unlocked: the shield stays
    /// up and the reminder stays unanswered, so the ritual card on Home still
    /// leads back here. Never trapping someone on a full-screen cover is also
    /// what App Review expects.
    private var notNowButton: some View {
        Button {
            router.isUnlockPresented = false
        } label: {
            Text(.unlockNotNow)
                .font(.brand(.semiBold, size: 16, relativeTo: .body))
                .foregroundStyle(.white.opacity(0.75))
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.pressable)
    }

    // MARK: Actions

    private func confirmThirst() {
        guard stage == .question else { return } // a second tap mid-transition
        dose = computeDose(for: feeling)
        stage = .dose
    }

    /// 50 ml a step, landing on a multiple of 50 (230 goes to 250 or 200),
    /// or one fluid ounce in imperial. Never below a few sips, never past
    /// what the add sheet accepts.
    private func adjustDose(_ steps: Int) {
        let units = settings.unitSystem
        let next: Int
        switch units {
        case .metric:
            let step = Self.doseStepMl
            next = steps > 0 ? (dose / step + steps) * step : ((dose - 1) / step + 1 + steps) * step
        case .imperial:
            next = units.stepped(ml: dose, by: steps, metricStep: Self.doseStepMl)
        }
        let clamped = min(max(next, doseRange.lowerBound), doseRange.upperBound)
        guard clamped != dose else { return }
        doseAdjusted = true
        dose = clamped
        withAnimation(reduceMotion ? nil : Motion.count) { shownDose = clamped }
    }

    private static let doseStepMl = 50

    /// A few sips at least, never past what the add sheet accepts.
    private var doseRange: ClosedRange<Int> {
        (settings.unitSystem == .metric ? Self.doseStepMl : UnitSystem.ml(fromFluidOunces: 2))...AddWaterSheet.maxCustomMl
    }

    private func computeDose(for value: Feeling) -> Int {
        let now = Date.now
        let window = settings.settings.window
        return Dose.ml(for: DoseInput(
            goalMl: settings.dailyGoalMl,
            drunkMl: hydration.todayTotalMl,
            now: now,
            windowEnd: Dose.windowEnd(sleep: window.sleep, now: now, calendar: .autoupdatingCurrent),
            intervalMin: window.intervalMin,
            feeling: value,
            temperatureC: Dose.temperature(temperature, hasPro: store.hasPro)
        ))
    }

    /// The climax: the water rises behind the confirmation, then the phone is
    /// released.
    private func drink() {
        guard stage == .dose else { return } // double tap would add twice
        do {
            try hydration.add(dose, source: .unlock)
        } catch {
            // The store logged and rolled back. Let the user retry once; after
            // that, release the phone anyway rather than trap them.
            saveFailures += 1
            guard saveFailures >= Self.maxSaveFailures else { return }
        }
        stage = .poured
        Haptics.celebrate()
        router.reminderFired = false
        Task { await reminders?.clearDeliveredReminders() }
        // The phone is free until the next reminder is due.
        blocker.unlockAfterDrinking(window: settings.settings.window)
    }
}

private extension AnyTransition {
    static var stageChange: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(y: 24)),
            removal: .opacity
        )
    }
}

#if DEBUG
#Preview {
    UnlockView().injecting(AppDependencies.preview(todayMl: [800]))
}
#endif
