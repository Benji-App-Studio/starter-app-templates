import SwiftUI

/// Berry, drawn in code and always alive: breathing, blinking, and moving over from one mood to the next.
/// With Reduce Motion Berry holds one fixed moment of each mood.
struct BerryView: View {
    let mood: BerryMood
    /// The height of the whole figure. There is room above for raised arms and a jump.
    var height: CGFloat = 120
    @State private var from = BerryPose()
    @State private var began = Date.now
    @State private var shown: BerryMood?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    @Environment(\.scenePhase) private var phase

    private static let blend = 0.28

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: reduceMotion || phase != .active)) { timeline in
            Canvas { context, size in
                let pose = reduceMotion ? mood.pose(at: mood.still) : pose(at: timeline.date)
                BerryArt.draw(pose, in: context, size: size, halo: scheme == .dark ? Color(hex: 0xF7E9EE) : nil)
            }
        }
        .frame(width: height * BerryArt.sheet.width / BerryArt.sheet.height, height: height)
        .accessibilityHidden(true)
        .onAppear { shown = mood }
        .onChange(of: mood) { old, _ in
            from = old.pose(at: Date.now.timeIntervalSince(began))
            began = .now
            shown = mood
        }
    }

    private func pose(at date: Date) -> BerryPose {
        let t = max(0, date.timeIntervalSince(began))
        let target = (shown ?? mood).pose(at: t)
        guard t < Self.blend else { return target }
        let share = t / Self.blend
        return from.mixed(with: target, by: share * share * (3 - 2 * share))
    }
}
