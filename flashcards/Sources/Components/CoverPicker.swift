import SwiftUI

/// The box fronts for a person's own deck, on a row that starts at the chosen one.
struct CoverPicker: View {
    @Binding var selection: DeckCover
    /// The cover a library deck came with. It stays a choice.
    var printed: DeckCover?

    var body: some View {
        ScrollViewReader { reader in
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach((printed.map { [$0] } ?? []) + DeckCover.own) { cover in
                        let isSelected = cover == selection
                        Button {
                            selection = cover
                        } label: {
                            Image(cover.art)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 66, height: 84)
                                .clipShape(.rect(cornerRadius: 10))
                                .padding(4)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.accent, lineWidth: isSelected ? 2.5 : 0)
                                }
                        }
                        .buttonStyle(PressStyle())
                        .id(cover)
                        .accessibilityLabel("\(cover.id) cover")
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
            .onAppear { reader.scrollTo(selection, anchor: .center) }
        }
        .animation(Motion.quick, value: selection)
        .haptic(.selection, trigger: selection)
    }
}
