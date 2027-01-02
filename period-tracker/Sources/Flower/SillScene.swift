import SwiftUI

/// The windowsill with the plant. The head sways a little in the air.
struct SillScene: View {
    let layout: SillLayout
    var pose: PosyPose?
    /// Nobody looks at it: nothing moves.
    var isPaused = false
    @Environment(FlowerStage.self) private var stage
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack(alignment: .topLeading) {
            SkyView(theme: model.homeTheme, layout: layout)
            PlantDrawing(part: .pot, layout: layout, growth: stage.growth, isDark: scheme == .dark)
            ZStack(alignment: .topLeading) {
                PlantDrawing(part: .plant, layout: layout, growth: stage.growth, isDark: scheme == .dark)
                head
            }
            .modifier(Sway(anchor: UnitPoint(x: 0.5, y: layout.soil.y / layout.size.height), isOn: !isPaused))
            PosyOnSill(pose: pose, isPlaying: !isPaused, size: posySize)
                .position(x: layout.size.width - posySize * 0.44, y: layout.foot + 5 - posySize * 0.46)
        }
        .frame(width: layout.size.width, height: layout.size.height)
    }

    private var posySize: CGFloat { min(150, max(92, layout.pot.height * 1.55)) }

    private var head: some View {
        FlowerDrawing(petals: stage.petals, palette: .living(accent: scheme == .dark ? AppConfig.accentDark : AppConfig.accentLight, isDark: scheme == .dark),
                      open: stage.open, chosen: stage.chosenPlace, lift: stage.lift, fall: stage.fall, place: .init(center: layout.center, radius: layout.radius))
            .frame(width: layout.size.width, height: layout.size.height)
            .scaleEffect(max(0.001, stage.bud), anchor: UnitPoint(x: 0.5, y: layout.center.y / layout.size.height))
    }
}

/// A slow movement of the plant round the earth in its pot. The picture turns as a whole, so nothing is drawn again.
private struct Sway: ViewModifier {
    let anchor: UnitPoint
    let isOn: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRight = false

    func body(content: Content) -> some View {
        content
            // Only the turn follows this endless animation, never the petals inside.
            .animation(isOn && !reduceMotion ? .easeInOut(duration: 4.2).repeatForever(autoreverses: true) : .smooth(duration: 0.6)) { plant in
                plant.rotationEffect(.degrees(isRight ? 0.9 : -0.9), anchor: anchor)
            }
            .onAppear { isRight = isOn && !reduceMotion }
            .onChange(of: isOn && !reduceMotion) { _, on in isRight = on }
    }
}
