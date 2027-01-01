import SwiftUI

/// The plate of one day, with what was eaten and moved on its two sides. Another day comes in from the
/// side on its own plate; a swipe over the table does the same.
struct DayPlate: View {
    let day: Int
    let eaten: Int
    let goal: Int
    let burned: Int
    let height: CGFloat
    let mix: SprinkleMix
    let isCovered: Bool
    let isHeld: Bool
    let goesForward: Bool
    let onTurn: (Int) -> Void
    /// What the plate shows while it waits for a sheet to close.
    @State private var held: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var shown: Int { held ?? eaten }
    private var scene: KitchenScene { KitchenScene(height: height) }

    private var mood: BerryMood {
        if isCovered { return .sleep }
        if shown == 0 { return .point }
        let share = Double(shown) / Double(max(goal + burned, 1))
        if share > 1.03 { return .rest }
        return share > 0.97 ? .cheer : .stand
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(alignment: .bottom) {
                side("eaten", shown)
                Spacer()
                side("burned", burned).opacity(burned > 0 ? 1 : 0).accessibilityHidden(burned == 0)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            PlateStage(size: scene.donut, look: DonutLook(eaten: Double(shown) / Double(max(goal + burned, 1)), mix: mix), mood: mood, isCovered: isCovered) {
                PlateNumberView(number: .left(eaten: shown, goal: goal, burned: burned), donut: scene.donut)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.8), value: shown)
            }
            .id(day)
            .transition(Motion.pass(forward: goesForward, reduceMotion: reduceMotion))
        }
        .frame(maxWidth: .infinity)
        .frame(height: height, alignment: .bottom)
        .contentShape(.rect)
        .gesture(DragGesture(minimumDistance: 24).onEnded { drag in
            guard abs(drag.translation.width) > 50, abs(drag.translation.width) > abs(drag.translation.height) * 1.5 else { return }
            onTurn(drag.translation.width < 0 ? 1 : -1)
        })
        .accessibilityAction(named: "Day before") { onTurn(-1) }
        .accessibilityAction(named: "Day after") { onTurn(1) }
        .onChange(of: isHeld) { _, holds in
            if holds {
                held = eaten
            } else {
                // The sheet needs a moment to be out of the way.
                Task {
                    try? await Task.sleep(for: .seconds(0.45))
                    held = nil
                }
            }
        }
        .onChange(of: day) { held = nil }
    }

    private func side(_ name: String, _ value: Int) -> some View {
        VStack(spacing: -2) {
            CountingNumber(value)
                .font(Theme.Typeface.number)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.8), value: value)
            Text(name).font(Theme.Typeface.caption)
        }
        .foregroundStyle(Theme.ink)
        .frame(width: 72)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) calories \(name)")
    }
}
