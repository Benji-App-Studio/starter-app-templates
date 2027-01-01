import SwiftUI

/// Every page that opens over a tab.
enum Route: Hashable {
    case habit(Habit)
    case print(FinishedSheet)
    case moods, manager, settings
}

extension View {
    /// The pages a tab's stack can open. A habit and a print grow out of the sheet that was tapped.
    func routes(in namespace: Namespace.ID) -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .habit(let habit):
                HabitPage(habit: habit)
                    .navigationTransition(.zoom(sourceID: route, in: namespace))
            case .print(let print):
                PrintPage(print: print)
                    .navigationTransition(.zoom(sourceID: route, in: namespace))
            case .moods: MoodsView()
            case .manager: HabitManagerView()
            case .settings: SettingsView()
            }
        }
    }
}
