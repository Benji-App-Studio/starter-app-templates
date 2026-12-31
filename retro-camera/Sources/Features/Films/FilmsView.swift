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
            .modifier(TabBarRoom())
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
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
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
