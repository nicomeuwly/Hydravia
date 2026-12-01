import SwiftUI

/// Today's water as the screen itself: a glass filling from the bottom, its
/// surface moving in two slow waves, with bubbles rising once the goal is
/// reached. Behind the add page, a lighter layer shows where the chosen
/// amount would take it.
struct Water: View {
    /// How full the screen is, 0…1 (see `level(progress:)`).
    let level: Double
    /// Where the amount being chosen would take it.
    var ghost: Double?
    var bubbles = false
    /// Off while the page is out of sight: no frames drawn for nothing.
    var isActive = true

    @Environment(\.isLuminanceReduced) private var isLuminanceReduced
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// An empty day still shows a little water, and a reached goal stops
    /// under the title and the clock, which must stay readable over it.
    static func level(progress: Double) -> Double {
        0.08 + 0.67 * min(max(progress, 0), 1)
    }

    var body: some View {
        let still = isLuminanceReduced || reduceMotion || !isActive
        // 20 frames a second is plenty for slow water, and spares the battery.
        TimelineView(.animation(minimumInterval: 1.0 / 20, paused: still)) { context in
            // Paused, the waves stay where they were rather than jump.
            let time = context.date.timeIntervalSinceReferenceDate
            ZStack {
                if let ghost {
                    Wave(level: ghost, phase: time * 1.7 + 1, amplitude: 4, wavelength: 120)
                        .fill(WatchPalette.foam.opacity(0.18))
                    Wave(level: ghost, phase: time * 1.7 + 1, amplitude: 4, wavelength: 120, crestOnly: true)
                        .stroke(WatchPalette.foam.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }
                Wave(level: level, phase: time * 1.1 + 2, amplitude: 5, wavelength: 150)
                    .fill(WatchPalette.secondaryBlue.opacity(0.55))
                Wave(level: level, phase: -time * 1.4, amplitude: 4, wavelength: 110)
                    .fill(Self.depth)
                Wave(level: level, phase: -time * 1.4, amplitude: 4, wavelength: 110, crestOnly: true)
                    .stroke(WatchPalette.foam.opacity(0.8), lineWidth: 1.5)
                if bubbles && !still {
                    Bubbles(level: level, time: time)
                }
            }
            .opacity(isLuminanceReduced ? 0.55 : 1)
        }
        .animation(.spring(duration: 1.1, bounce: 0.3), value: level)
        .animation(.snappy, value: ghost)
        .accessibilityHidden(true)
    }

    /// Lighter by the surface, deep at the bottom of the screen.
    private static let depth = LinearGradient(
        colors: [WatchPalette.foam.opacity(0.85), WatchPalette.waterSurface, WatchPalette.waterDeep],
        startPoint: .top, endPoint: .bottom
    )
}

/// The water under a moving surface; only the surface line with `crestOnly`.
private nonisolated struct Wave: Shape {
    var level: Double
    var phase: Double
    let amplitude: CGFloat
    let wavelength: CGFloat
    var crestOnly = false

    // Only the level animates: the phase moves with the clock.
    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let surface = rect.maxY - rect.height * level
        var path = Path()
        var x = rect.minX
        let start = CGPoint(x: x, y: y(at: x, surface: surface))
        if crestOnly {
            path.move(to: start)
        } else {
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: start)
        }
        while x < rect.maxX {
            x = min(x + 4, rect.maxX)
            path.addLine(to: CGPoint(x: x, y: y(at: x, surface: surface)))
        }
        if !crestOnly {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }

    private func y(at x: CGFloat, surface: CGFloat) -> CGFloat {
        surface + amplitude * sin(2 * .pi * x / wavelength + phase)
    }
}

/// Bubbles rising through the water, as on the iPhone: each its own size,
/// pace, sway and depth (fainter ones read further back), and each rise
/// starting from a new spot across the glass, so they never line up.
private struct Bubbles: View {
    let level: Double
    let time: Double

    private static let count = 14

    var body: some View {
        Canvas { context, size in
            let depth = size.height * level
            guard depth > 20 else { return }
            // A bubble starts just under the bottom and is gone just under
            // the surface.
            let travel = depth + 12
            for index in 0..<Self.count {
                let n = Double(index)
                // Fixed per bubble: bigger ones rise faster.
                let diameter = 2.5 + 5.5 * hash(n, 1)
                let speed = 9 + diameter * 2.2 + 6 * hash(n, 2)
                let distance = time * speed + travel * hash(n, 3)
                let rise = (distance / travel).rounded(.down)
                let risen = distance - rise * travel
                // New for every rise: where it starts, how faint, how it sways.
                let x = size.width * (0.06 + 0.88 * hash(n, 4 + rise))
                let peak = 0.14 + 0.3 * hash(n, 5 + rise)
                let sway = (1.5 + 3 * hash(n, 6 + rise)) * sin(time * (1.2 + 1.4 * hash(n, 7)) + 6 * hash(n, 8))
                let y = size.height + 6 - risen
                // Fades in from the bottom, out over the last stretch.
                let underSurface = y - (size.height - depth)
                let fadeOut = min(1, max(0, underSurface / 26))
                let fadeIn = min(1, risen / 24)
                let opacity = peak * fadeIn * fadeOut * fadeOut
                guard opacity > 0.01 else { continue }
                let rect = CGRect(x: x + sway - diameter / 2, y: y - diameter / 2, width: diameter, height: diameter)
                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(opacity)))
            }
        }
    }

    /// A stable pseudo-random value in 0 ..< 1 for bubble `n` and a salt.
    private func hash(_ n: Double, _ salt: Double) -> Double {
        let value = sin(n * 127.1 + salt * 311.7) * 43_758.545_3
        return value - value.rounded(.down)
    }
}
