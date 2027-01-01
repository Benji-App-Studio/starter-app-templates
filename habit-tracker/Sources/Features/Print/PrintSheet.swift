import Foundation

/// Which print a sheet carries: the habit's icon and ink, and the ground that changes with every new
/// sheet. Two sheets with the same values are the same picture.
nonisolated struct PrintSheet: Hashable, Sendable {
    /// Days of ink on one finished sheet.
    static let length = 20

    let icon: String
    /// The ink of the picture itself: the color the person picked for the habit.
    let ink: HabitColor
    /// The ink behind it.
    let ground: HabitColor
    let layout: PrintLayout

    init(icon: String, ink: HabitColor, ground: HabitColor, layout: PrintLayout) {
        self.icon = icon
        self.ink = ink
        self.ground = ground
        self.layout = layout
    }

    /// Sheet `number` (0 for the first) of a habit. The habit's own ink always stays; the ground ink
    /// and the layout move on with each sheet, and start at another place for each habit.
    init(icon: String, ink: HabitColor, number: Int, habitID: UUID) {
        let start = Int(habitID.uuid.0) + Int(habitID.uuid.15)
        let grounds = ink.grounds
        let layouts = PrintLayout.allCases
        self.init(
            icon: icon,
            ink: ink,
            ground: grounds[(start + number) % grounds.count],
            layout: layouts[(start / 3 + number * 3) % layouts.count]
        )
    }
}
