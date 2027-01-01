import SwiftUI

/// How the table looks on one page. The pages of the first run only differ in these values, so the donut
/// and Berry move over from page to page and are never swapped.
struct KitchenScene: Equatable {
    /// From the lower edge of the status bar to the plate's lower edge.
    var height: CGFloat
    /// Kept free above the plate; the day page has its title and its week there.
    var top: CGFloat = 0
    var look = DonutLook()
    var mood = BerryMood.stand
    /// Where Berry stands on the rim, 0...1 clockwise from the top. Nil: at the last bite.
    var berryAt: Double?
    var number: PlateNumber?

    /// The plate of the day page. The last page of the first run has it in the same place.
    /// A short phone gets a much smaller one, so that there is something to tap below it.
    static func dayPlate(in height: CGFloat) -> CGFloat { min(330, max(180, height * 0.6 - 198)) }

    /// The cloth shows this much under the plate.
    static let foot: CGFloat = 26
    /// The largest donut that fits with Berry on top of it.
    var donut: CGFloat { max(0, (height - top - 20) / 1.42) }
}

/// The table: cloth, plate, donut and Berry.
struct KitchenHeader: View {
    let scene: KitchenScene

    var body: some View {
        PlateStage(size: scene.donut, look: scene.look, mood: scene.mood, berryAt: scene.berryAt) {
            // Always there, so it stays in the middle while the donut grows, and counts up from 0.
            PlateNumberView(number: scene.number ?? PlateNumber(value: 0, caption: "", spoken: ""), donut: scene.donut)
                .opacity(scene.number == nil ? 0 : 1)
        }
        .frame(height: scene.height, alignment: .bottom)
        .padding(.bottom, KitchenScene.foot)
        .frame(maxWidth: .infinity)
        .background { TableCloth().ignoresSafeArea(edges: .top) }
    }
}
