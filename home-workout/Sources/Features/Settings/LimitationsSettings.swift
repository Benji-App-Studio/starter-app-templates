import SwiftUI

/// The limitations, editable after onboarding. Every workout updates at once.
struct LimitationsSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Limitation.allCases) { limitation in
                    OptionRow(title: limitation.title, subtitle: limitation.detail, symbol: limitation.symbol,
                              isSelected: model.limitations.contains(limitation), isSquare: true) {
                        if model.limitations.contains(limitation) {
                            model.limitations.remove(limitation)
                        } else {
                            model.limitations.insert(limitation)
                        }
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Work around")
        .sensoryFeedback(.selection, trigger: model.limitations)
    }
}
