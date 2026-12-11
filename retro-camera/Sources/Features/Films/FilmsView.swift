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

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Picker("Show", selection: $lovedOnly) {
                        Text("All films").tag(false)
                        Text("Loved").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if films.isEmpty {
                        Text("Tap the heart on a film to keep it here.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .padding(.top, Theme.Spacing.xl)
                    } else {
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                            ForEach(Array(films.enumerated()), id: \.element.id) { index, film in
                                FilmCard(
                                    film: film,
                                    sample: SampleLibrary.name(for: FilmCatalog.all.firstIndex(of: film) ?? index),
                                    isLoved: model.isFavorite(film.id),
                                    isLocked: film.isPro && !model.entitled,
                                    onLove: { model.toggleFavorite(film.id) },
                                    onTry: { tryFilm(film) }
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.step, value: lovedOnly)
            }
            .background(Theme.background)
            .navigationTitle("Films")
            .photosPicker(isPresented: $pickerShown, selection: $pickerItem, matching: .images)
            .onChange(of: pickerItem) { _, item in open(item) }
            .sensoryFeedback(.selection, trigger: model.favoriteFilms)
            .noticeAlert($notice)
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

private struct FilmCard: View {
    let film: FilmPreset
    let sample: String
    let isLoved: Bool
    let isLocked: Bool
    let onLove: () -> Void
    let onTry: () -> Void

    @State private var source: SourceImage?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button(action: onTry) {
                RenderedPhoto(source: source, recipe: EditRecipe(presetID: film.id, crop: .fourFive), maxPixel: 500)
                    .aspectRatio(4.0 / 5.0, contentMode: .fit)
                    .clipShape(.rect(cornerRadius: Theme.Radius.print))
                    .overlay(alignment: .topLeading) {
                        if isLocked { ProBadge().padding(Theme.Spacing.xs) }
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Try \(film.name)")
            .accessibilityHint(film.note)

            HStack(alignment: .top, spacing: Theme.Spacing.xxs) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(film.name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(film.note)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2, reservesSpace: true)
                }
                Spacer(minLength: 0)
                Button(isLoved ? "Remove from loved" : "Love", systemImage: isLoved ? "heart.fill" : "heart", action: onLove)
                    .labelStyle(.iconOnly)
                    .foregroundStyle(isLoved ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.sm)
            }
        }
        .task { source = SampleLibrary.source(sample) }
    }
}
