import PhotosUI
import SwiftUI

/// Every film, shown on our sample photos. Heart the ones you like; tap one to try it on a photo.
struct FilmsView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio

    @State private var lovedOnly = false
    @State private var pending: FilmPreset?
    @State private var pickerShown = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var notice: Notice?

    private var films: [FilmPreset] {
        lovedOnly ? FilmCatalog.all.filter { model.isFavorite($0.id) } : FilmCatalog.all
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    if lovedOnly {
                        if films.isEmpty {
                            Text("Tap the heart on a film to keep it here.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.top, Theme.Spacing.xl)
                        } else {
                            shelf(title: "Loved", films: films)
                        }
                    } else {
                        ForEach(FilmShelf.allCases) { item in
                            shelf(title: item.title, films: item.films)
                        }
                    }
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: lovedOnly)
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                Masthead(title: lovedOnly ? "Loved films" : "Films") {
                    Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
                } trailing: {
                    RoundIconButton(title: "Loved films", symbol: lovedOnly ? "heart.fill" : "heart", isOn: lovedOnly) {
                        lovedOnly.toggle()
                    }
                }
                .background(Theme.background)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .photosPicker(isPresented: $pickerShown, selection: $pickerItem, matching: .images)
            .onChange(of: pickerItem) { _, item in open(item) }
            .sensoryFeedback(.selection, trigger: model.favoriteFilms)
            .noticeAlert($notice)
        }
    }

    /// One shelf: a serif title and a row of tall film cards.
    private func shelf(title: String, films: [FilmPreset]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: title)
                .padding(.horizontal, Theme.Spacing.gutter)
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(films) { film in
                        FilmCard(
                            film: film,
                            scene: SceneShelf.name(for: FilmCatalog.all.firstIndex(of: film) ?? 0),
                            isLoved: model.isFavorite(film.id),
                            isLocked: film.isPro && !model.entitled,
                            onLove: { model.toggleFavorite(film.id) },
                            onTry: { tryFilm(film) }
                        )
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func tryFilm(_ film: FilmPreset) {
        pending = film
        pickerShown = true
    }

    private func open(_ item: PhotosPickerItem?) {
        guard let item, let film = pending else { return }
        pickerItem = nil
        Task {
            guard let source = await PickedPhoto.source(from: item) else {
                notice = Notice(title: "Could not open that photo", message: "Try another one.")
                return
            }
            studio.edit(source, recipe: EditRecipe(presetID: film.id))
        }
    }
}

/// A film on one of our photos in a tall card: its name in serif italic over the foot of the
/// photo, a heart at the top, and "Try film" to pick a photo for it. The note sits underneath.
private struct FilmCard: View {
    let film: FilmPreset
    let scene: String
    let isLoved: Bool
    let isLocked: Bool
    let onLove: () -> Void
    let onTry: () -> Void

    private let width: CGFloat = 176

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button(action: onTry) {
                Color.clear
                    .frame(width: width, height: width * 1.36)
                    .overlay { ScenePhoto(name: scene, recipe: EditRecipe(presetID: film.id), maxPixel: 600) }
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                            .frame(height: 110)
                    }
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(film.name)
                                .font(.system(.title3, design: .serif, weight: .semibold).italic())
                                .foregroundStyle(Theme.Darkroom.paper)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                            Text("Try film")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.Darkroom.paperInk)
                                .padding(.horizontal, Theme.Spacing.sm)
                                .padding(.vertical, 6)
                                .background(Theme.Darkroom.paper, in: .capsule)
                        }
                        .padding(Theme.Spacing.sm)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    }
                    .clipShape(.rect(cornerRadius: Theme.Radius.cell))
                    .overlay(alignment: .topLeading) {
                        if isLocked { ProBadge().padding(Theme.Spacing.xs) }
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Try \(film.name)")
            .accessibilityValue(isLocked ? "Pro" : "")
            .accessibilityHint(film.note)
            .overlay(alignment: .topTrailing) {
                Button(isLoved ? "Remove \(film.name) from loved" : "Love \(film.name)",
                       systemImage: isLoved ? "heart.fill" : "heart", action: onLove)
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isLoved ? Theme.accent : Theme.Darkroom.paper)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 34, height: 34)
                    .background(.black.opacity(0.3), in: .circle)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .padding(2)
            }

            Text(film.note)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(2, reservesSpace: true)
                .frame(width: width, alignment: .leading)
        }
    }
}
