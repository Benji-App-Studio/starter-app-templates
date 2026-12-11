import SwiftUI

/// A plain list of classes: a category, "All new", or a row from Home.
struct ClassListView: View {
    let title: String
    let subtitle: String?
    let classes: [StretchClass]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .padding(.bottom, Theme.Spacing.xs)
                }
                ForEach(classes) { item in
                    ClassRow(item: item, showsSchedule: true)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle(title)
    }
}
