import SwiftUI

/// The plate with the donut, Berry and the number in the middle. This is the one object of the app: the
/// quiz makes it, the price page keeps it, and each food logged takes a bite out of it.
///
/// A bigger `eaten` is eaten in two to four bites with Berry at the edge; a smaller one grows back.
struct PlateStage<Center: View>: View {
    /// The width of the donut. The plate is a quarter wider.
    let size: CGFloat
    var look: DonutLook
    var mood = BerryMood.stand
    var isCovered = false
    /// Where Berry stands on the rim. Nil: at the edge of the last bite.
    var berryAt: Double?
    let center: Center
    /// What the donut shows. It only follows `look.eaten`, bite by bite, so a new value never jumps.
    @State private var eaten: Double
    @State private var bite = 0
    @State private var action: BerryMood?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(size: CGFloat, look: DonutLook, mood: BerryMood = .stand, isCovered: Bool = false, berryAt: Double? = nil, @ViewBuilder center: () -> Center) {
        self.size = size
        self.look = look
        self.mood = mood
        self.isCovered = isCovered
        self.berryAt = berryAt
        self.center = center()
        _eaten = State(initialValue: look.eaten)
    }

    private var plate: CGFloat { size * 1.25 }
    private var shownLook: DonutLook {
        var shown = look
        shown.eaten = eaten
        return shown
    }

    var body: some View {
        let stand = DonutArt.edge(berryAt ?? min(shownLook.eaten, 1))
        ZStack {
            Plate(crumbs: shownLook.eaten).frame(width: plate, height: plate)
            DonutView(look: shownLook).frame(width: size, height: size)
            center
                .frame(width: size * DonutArt.hole * 0.94, height: size * DonutArt.hole * 0.94)
                // Moves with the plate as one piece; words alone would jump to their new place.
                .geometryGroup()
            CrumbBurst(bite: bite, origin: UnitPoint(x: 0.5 + cos(stand.radians) * 0.3, y: 0.5 + sin(stand.radians) * 0.3))
                .frame(width: plate, height: plate)
            if isCovered {
                GlassDome()
                    .frame(width: plate * 1.02, height: plate * 1.02)
                    .transition(reduceMotion ? .opacity : .scale(scale: 1.7).combined(with: .opacity))
            }
            BerryView(mood: action ?? mood, height: size * 0.46)
                .modifier(RimPosition(angle: stand, radius: size * 0.53, lift: size * 0.05))
        }
        .frame(width: plate, height: plate)
        .animation(reduceMotion ? Motion.quick : Motion.dome, value: isCovered)
        .task(id: look.eaten) { await follow() }
    }

    /// Takes the shown donut to the real one.
    private func follow() async {
        let start = eaten, goal = look.eaten
        guard goal != start else { return action = nil }
        guard !reduceMotion else {
            withAnimation(Motion.quick) { eaten = goal }
            return
        }
        if goal > start {
            let bites = min(4, max(2, Int(((goal - start) / 0.07).rounded(.up))))
            action = .eat
            for step in 1...bites {
                withAnimation(Motion.bite) { eaten = start + (goal - start) * Double(step) / Double(bites) }
                bite += 1
                try? await Task.sleep(for: .seconds(0.34))
                if Task.isCancelled { return }
            }
        } else {
            action = .walk
            withAnimation(Motion.growBack) { eaten = goal }
            try? await Task.sleep(for: .seconds(0.7))
            if Task.isCancelled { return }
        }
        action = nil
    }
}

/// Puts a view on the rim, and moves it along the rim the short way, not straight across the plate.
private struct RimPosition: ViewModifier, @MainActor Animatable {
    /// The direction from the middle of the plate. Two numbers, because an angle would go from 350° to 10°
    /// all the way around.
    var x: Double
    var y: Double
    let radius: CGFloat
    let lift: CGFloat

    init(angle: Angle, radius: CGFloat, lift: CGFloat) {
        x = cos(angle.radians)
        y = sin(angle.radians)
        self.radius = radius
        self.lift = lift
    }

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(x, y) }
        set { (x, y) = (newValue.first, newValue.second) }
    }

    func body(content: Content) -> some View {
        let length = max((x * x + y * y).squareRoot(), 0.001)
        content.offset(x: x / length * radius, y: y / length * radius - lift)
    }
}
