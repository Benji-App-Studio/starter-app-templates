import Foundation

/// A row of classes on Home that comes from an onboarding answer: desk days, an active week, a sport.
struct HomeRow: Identifiable {
    let id: String
    let title: String
    let classes: [StretchClass]

    /// At most four, in a fixed order.
    static func rows(for model: AppModel) -> [HomeRow] {
        var rows: [HomeRow] = []
        if model.routine == .office {
            rows.append(HomeRow(id: "desk", title: "For your desk days", classes: Catalog.classes(in: .desk)))
        }
        if model.exercise?.isActive == true {
            rows.append(HomeRow(id: "recovery", title: "Recovery for active weeks", classes: Catalog.classes(in: .recovery)))
        }
        for preference in FitnessPreference.allCases where model.preferences.contains(preference) {
            let row = HomeRow(id: preference.rawValue, title: preference.rowTitle,
                              classes: Catalog.classes.filter { $0.focus == preference.area })
            if !row.classes.isEmpty, !rows.contains(where: { $0.title == row.title }) { rows.append(row) }
        }
        return Array(rows.prefix(4))
    }
}
