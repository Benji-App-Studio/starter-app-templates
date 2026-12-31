import SwiftUI

/// The photo in the editor. A new film slides over it like a filter; touch and hold slides the
/// film off to show the original in the same crop and border.
struct EditorPhoto: View {
    let editor: EditorModel

    @State private var showsOriginal = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let preview = editor.preview {
                FilterSlide(progress: showsOriginal ? 1 : 0) {
                    FilmChange(before: editor.previousPreview.map(PrintImage.init), after: PrintImage(image: preview))
                        .id(editor.filmChanges)
                } after: {
                    PrintImage(image: editor.original ?? preview)
                }
                .aspectRatio(preview.aspect, contentMode: .fit)
                .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: preview.aspect)
            } else {
                ProgressView().tint(Theme.Darkroom.ink)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .top) {
            ZStack {
                if showsOriginal {
                    Text("Original")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.Darkroom.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.Darkroom.scrim, in: .capsule)
                        .padding(.top, Theme.Spacing.xs)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .transition(Uncovered())
                }
            }
        }
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: 0.12, perform: {}, onPressingChanged: { pressing in
            withAnimation(Motion.reduced(Motion.filterQuick, reduceMotion: reduceMotion)) { showsOriginal = pressing }
        })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Photo with \(editor.recipe.preset.name)")
        .accessibilityHint("Touch and hold to see the original")
    }
}
