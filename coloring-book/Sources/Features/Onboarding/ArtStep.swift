import SwiftUI

/// "What types of artwork do you enjoy coloring?": painted covers in two columns, pick any.
struct ArtStep: View {
    @Binding var picked: Set<String>
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(OnboardingConfig.artOptions, id: \.self) { id in
                if let category = Library.category(id) {
                    SelectableCard(isSelected: picked.contains(id), label: category.title) {
                        picked.formSymmetricDifference([id])
                    } content: {
                        Image(decorative: category.coverName)
                            .resizable()
                            .aspectRatio(1, contentMode: .fit)
                            .overlay(alignment: .bottom) {
                                LinearGradient(colors: [.black.opacity(0), .black.opacity(0.62)], startPoint: .top, endPoint: .bottom)
                                    .frame(height: 72)
                            }
                            .overlay(alignment: .bottomLeading) {
                                Text(category.title)
                                    .font(Theme.Typeface.section)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .padding(Theme.Spacing.sm)
                            }
                            .clipShape(.rect(cornerRadius: Theme.Radius.control - 2))
                    }
                }
            }
        }
    }
}
