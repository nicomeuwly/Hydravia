import HydraviaCore
import HydraviaData
import SwiftUI

/// The amount to add, over today's water: the Digital Crown or a slide up
/// and down the screen sets it, a lighter layer shows where it would take the
/// glass, and the favourites jump straight to an amount.
struct PourPage: View {
    let local: WatchLocalState
    let now: Date
    let favoritesMl: [Int]
    let isActive: Bool
    let pour: (Int) -> Void

    /// The last amount added from here, picked again next time (0 before
    /// the first).
    @AppStorage("watch.pourMl") private var lastPourMl = 0
    /// The amount in the unit shown (ml, or whole fl oz), which the crown
    /// turns and a slide moves.
    @State private var value: Double = 0
    @State private var slideStart: Double?
    /// Set by a tap on Add until the page shows again: a second tap while
    /// the page slides away adds nothing.
    @State private var poured = false
    @FocusState private var crownFocused: Bool

    private var units: UnitSystem { local.state.unitSystem }
    private var amountMl: Int { units.ml(fromInput: Int(value.rounded())) }
    private var shownValue: Int { Int(value.rounded()) }

    /// 50 ml to 2 l, in 10 ml steps; 2 to 67 oz, one by one.
    private var range: ClosedRange<Double> {
        switch units {
        case .metric: 50...2000
        case .imperial: 2...67
        }
    }

    private var step: Double {
        switch units {
        case .metric: 10
        case .imperial: 1
        }
    }

    /// Points of slide per step.
    private static let slidePerStep: CGFloat = 6

    var body: some View {
        let consumed = local.todayMl(at: now)
        let goal = local.state.goalMl
        VStack(spacing: 6) {
            Spacer(minLength: 0)
            amount
            Spacer(minLength: 0)
            favorites
            addButton
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Water(level: Water.level(progress: HydrationGoal.progress(consumedMl: consumed, goalMl: goal)),
                  ghost: Water.level(progress: HydrationGoal.progress(consumedMl: consumed + amountMl, goalMl: goal)),
                  isActive: isActive)
                .ignoresSafeArea()
        }
        .focusable()
        .focused($crownFocused)
        .focusEffectDisabled()
        .digitalCrownRotation($value, from: range.lowerBound, through: range.upperBound, by: step,
                              sensitivity: .medium, isContinuous: false, isHapticFeedbackEnabled: false)
        // A tick per step the user makes, not when the page sets itself up.
        .sensoryFeedback(.selection, trigger: amountMl) { old, _ in isActive && old > 0 }
        .onAppear(perform: start)
        // The amount is kept in the unit shown: a new unit starts it over.
        .onChange(of: units) { start() }
        // The page is built before it shows: the crown is claimed once it
        // does, a turn later, when focus can be taken.
        .task(id: isActive) {
            if isActive { poured = false }
            crownFocused = isActive
        }
    }

    /// "+250 ml" and how to change it. Sliding up adds, sliding down takes
    /// away; the page's own swipe stays on the rest of the screen.
    private var amount: some View {
        VStack(spacing: 2) {
            Amount(ml: amountMl, units: units, size: 44, sign: "+")
            Text(.watchPourHint)
                .font(.brand(.regular, size: 12, relativeTo: .caption))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .shadow(color: WatchPalette.waterDeep.opacity(0.6), radius: 4)
        .frame(maxWidth: .infinity, minHeight: 90)
        .contentShape(.rect)
        .highPriorityGesture(slide)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.watchPourAmountLabel))
        .accessibilityValue(Text(verbatim: units.volume(ml: amountMl)))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: set(value + step)
            case .decrement: set(value - step)
            @unknown default: break
            }
        }
    }

    private var slide: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { drag in
                let start = slideStart ?? value
                slideStart = start
                let steps = (-drag.translation.height / Self.slidePerStep).rounded()
                set(start + steps * step)
            }
            .onEnded { _ in slideStart = nil }
    }

    /// The favourite amounts, one tap to pick (not to add).
    private var favorites: some View {
        HStack(spacing: 5) {
            ForEach(favoritesMl, id: \.self) { ml in
                let picked = units.wholeInputValue(ml: ml) == shownValue
                Button {
                    withAnimation(.snappy) { set(Double(units.wholeInputValue(ml: ml))) }
                } label: {
                    Text(verbatim: units.volume(ml: ml))
                        .font(.brand(.semiBold, size: 12, relativeTo: .caption))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(picked ? WatchPalette.waterDeep : .white)
                        .frame(maxWidth: .infinity, minHeight: 26)
                        .background(picked ? AnyShapeStyle(.white) : AnyShapeStyle(.white.opacity(0.16)), in: .capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(picked ? .isSelected : [])
            }
        }
    }

    private var addButton: some View {
        Button {
            let ml = amountMl
            guard !poured, WatchPour.validAmounts.contains(ml) else { return }
            poured = true
            lastPourMl = ml
            pour(ml)
        } label: {
            Label { Text(.watchPourButton) } icon: { Image(systemName: "drop.fill") }
                .font(.brand(.bold, size: 16, relativeTo: .body))
                .foregroundStyle(WatchPalette.waterDeep)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(.white, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }

    /// The last amount added, or the first favourite, on the unit's grid.
    private func start() {
        let ml = lastPourMl > 0 ? lastPourMl : (favoritesMl.first ?? units.defaultFavoritesMl[0])
        let shown = Double(units.wholeInputValue(ml: ml))
        set(units == .metric ? (shown / step).rounded() * step : shown)
    }

    private func set(_ newValue: Double) {
        value = min(max(newValue, range.lowerBound), range.upperBound)
    }
}

/// Sinks a little under the finger.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}
