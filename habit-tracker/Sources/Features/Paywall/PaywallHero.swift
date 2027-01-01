import SwiftData
import SwiftUI

/// A piece of wall: the person's own sheet in the middle, finished, between two other prints.
struct PaywallHero: View {
    let feature: ProFeature
    let isFirstRun: Bool
    let side: CGFloat

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var isHung = false

    private var own: PrintSheet {
        habits.first?.sheet(0) ?? PrintSheet(icon: "habit-heart", ink: .coral, ground: .butter, layout: .sun)
    }

    /// The prints beside it show what was asked for.
    private var others: (PrintSheet, PrintSheet) {
        switch feature {
        case .quitHabits:
            (PrintSheet(icon: "habit-nosmoking", ink: .teal, ground: .rose, layout: .full), PrintSheet(icon: "habit-nocoffee", ink: .peach, ground: .teal, layout: .rings))
        case .moodChart:
            (PrintSheet(icon: "mood-great", ink: .butter, ground: .lavender, layout: .sun), PrintSheet(icon: "mood-calm", ink: .sky, ground: .butter, layout: .full))
        default:
            (PrintSheet(icon: "habit-guitar", ink: .peach, ground: .teal, layout: .slope), PrintSheet(icon: "habit-plant", ink: .mint, ground: .rose, layout: .full))
        }
    }

    var body: some View {
        ZStack {
            print(others.0, side: side * 0.72, tilt: -5)
                .offset(x: isHung ? -side * 0.72 : -side * 3)
            print(others.1, side: side * 0.72, tilt: 4)
                .offset(x: isHung ? side * 0.72 : side * 3)
            print(own, side: side, tilt: 0)
                .modifier(Arrival(origin: isFirstRun && !reduceMotion ? model.places.firstRun : nil))
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                    if isFirstRun { model.places.firstRun = frame }
                }
        }
        .frame(height: side + 8)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(reduceMotion ? nil : Motion.sheet.delay(0.15)) { isHung = true }
        }
    }

    private func print(_ sheet: PrintSheet, side: CGFloat, tilt: Double) -> some View {
        PrintView(sheet: sheet, days: Double(PrintSheet.length))
            .padding(Theme.Size.margin * 0.75)
            .sheetOfPaper()
            .frame(width: side, height: side)
            .rotationEffect(.degrees(tilt))
    }
}
