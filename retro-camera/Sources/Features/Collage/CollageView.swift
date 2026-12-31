import SwiftUI

/// The collage tab: templates on shelves, each shelf a mood with its own paper and photos. Tap a
/// sheet to start it with that paper.
struct CollageView: View {
    @Environment(StudioModel.self) private var studio
    @State private var images: [String: [Int: UIImage]] = [:]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    Text("Pick a sheet, drop in your photos, give them one film and a line of text.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Theme.Spacing.gutter)
                    ForEach(CollageShelf.all) { shelf in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionHeader(title: shelf.title)
                                .padding(.horizontal, Theme.Spacing.gutter)
                            ScrollView(.horizontal) {
                                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                                    ForEach(shelf.layouts) { layout in
                                        sheet(layout, shelf: shelf)
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.gutter)
                                .padding(.vertical, Theme.Spacing.xs)
                            }
                            .scrollIndicators(.hidden)
                        }
                    }
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
            }
            .modifier(TabBarRoom())
            .safeAreaInset(edge: .top, spacing: 0) {
                Masthead(title: "Collage") {
                    Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
                } trailing: {
                    Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
                }
                .background(Theme.background)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .task {
                // Each shelf renders on its own, so the first shelf is not held up by the others.
                await withTaskGroup(of: Void.self) { group in
                    for shelf in CollageShelf.all {
                        group.addTask { await load(shelf) }
                    }
                }
            }
        }
    }

    private func sheet(_ layout: CollageLayout, shelf: CollageShelf) -> some View {
        let width: CGFloat = 156
        return Button {
            studio.collage = CollageStart(layout: layout, paper: shelf.paper, filmID: shelf.filmID)
        } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                CollageCanvas(layout: layout, images: images[shelf.id] ?? [:], paper: shelf.paper,
                              caption: shelf.caption, size: CGSize(width: width, height: width / CollageLayout.aspect))
                    .clipShape(.rect(cornerRadius: Theme.Radius.print))
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.print).strokeBorder(Theme.hairline))
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                VStack(alignment: .leading, spacing: 2) {
                    Text(layout.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(layout.line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2, reservesSpace: true)
                }
                .frame(width: width, alignment: .leading)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(layout.title), \(shelf.title). \(layout.line)")
    }

    private func load(_ shelf: CollageShelf) async {
        guard images[shelf.id] == nil else { return }
        var set: [Int: UIImage] = [:]
        for (index, name) in shelf.scenes.enumerated() {
            let picture = SamplePicture(name: name, recipe: EditRecipe(presetID: shelf.filmID), maxPixel: 420)
            guard let image = await picture.make()
            else { continue }
            set[index] = UIImage(cgImage: image.cgImage)
        }
        withAnimation(Motion.step) { images[shelf.id] = set }
    }
}
