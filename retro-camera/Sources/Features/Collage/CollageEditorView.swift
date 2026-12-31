import PhotosUI
import SwiftData
import SwiftUI

/// Building a collage: tap a slot to fill it, choose one film for every photo, a paper colour and
/// a caption. Saving renders the sheet at 1600 px wide and files it in the roll.
struct CollageEditorView: View {
    private let start: CollageStart

    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var sources: [Int: SourceImage] = [:]
    @State private var images: [Int: UIImage] = [:]
    /// The photos in the film before this one, for the slide from one to the other.
    @State private var previousImages: [Int: UIImage]?
    @State private var filmChanges = 0
    /// The film the photos on the sheet are developed with.
    @State private var developedFilm: String
    @State private var filmID: String
    @State private var paper: CollagePaper
    @State private var caption = ""
    @State private var activeSlot: Int?
    @State private var pickerShown = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var isSaving = false
    @State private var showsPaywall = false
    @State private var notice: Notice?
    @State private var savedCount = 0

    init(start: CollageStart) {
        self.start = start
        _paper = State(initialValue: start.paper)
        _filmID = State(initialValue: start.filmID)
        _developedFilm = State(initialValue: start.filmID)
    }

    private var layout: CollageLayout { start.layout }
    private var isComplete: Bool { images.count == layout.slotCount }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            GeometryReader { proxy in
                let size = fitted(in: proxy.size)
                ZStack(alignment: .topLeading) {
                    FilmChange(before: previousImages.map { canvas($0, size: size) }, after: canvas(images, size: size))
                        .id(filmChanges)
                    ForEach(Array(layout.slots(in: size).enumerated()), id: \.offset) { index, rect in
                        Button {
                            activeSlot = index
                            pickerShown = true
                        } label: {
                            ZStack {
                                Color.clear
                                if images[index] == nil {
                                    Image(systemName: "plus")
                                        .font(.title2.weight(.medium))
                                        .foregroundStyle(paper.ink.opacity(0.6))
                                }
                            }
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .frame(width: rect.width, height: rect.height)
                        .offset(x: rect.minX, y: rect.minY)
                        .accessibilityLabel(images[index] == nil ? "Add photo \(index + 1)" : "Change photo \(index + 1)")
                    }
                }
                .frame(width: size.width, height: size.height)
                .clipShape(.rect(cornerRadius: Theme.Radius.print))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(Motion.step, value: paper)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            controls
        }
        .background(Theme.Darkroom.background)
        // Also behind the rounded corners of the keyboard.
        .presentationBackground(Theme.Darkroom.background)
        .photosPicker(isPresented: $pickerShown, selection: $pickerItem, matching: .images)
        .onChange(of: pickerItem) { _, item in load(item) }
        .task(id: filmID) { await redevelopAll() }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
                .appColorScheme(presenterScheme: .dark)
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { showsPaywall = false }
        }
        .sensoryFeedback(.selection, trigger: paper)
        .sensoryFeedback(.selection, trigger: filmID)
        .sensoryFeedback(.impact(weight: .light), trigger: images.count)
        .sensoryFeedback(.success, trigger: savedCount)
        .noticeAlert($notice)
    }

    private var topBar: some View {
        HStack {
            CloseButton(hasChanges: !sources.isEmpty || !caption.isEmpty, question: "Discard this collage?",
                        message: "It is not in your roll yet.", onClose: { dismiss() })
                .frame(minWidth: 72, alignment: .leading)
            Spacer()
            Text(layout.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.Darkroom.ink)
            Spacer()
            Button(action: save) {
                Group {
                    if isSaving {
                        ProgressView().tint(Theme.Darkroom.background)
                    } else {
                        Text("Save")
                    }
                }
                .font(.headline)
                .foregroundStyle(Theme.Darkroom.background)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minWidth: 72, minHeight: 36)
                .background(Theme.Darkroom.accent, in: .capsule)
                .opacity(isComplete ? 1 : 0.4)
                .frame(minHeight: Theme.Size.tap)
                .padding(.trailing, Theme.Spacing.gutter - Theme.Spacing.discGutter)
            }
            .buttonStyle(PressStyle())
            .disabled(!isComplete || isSaving)
            .accessibilityHint(isComplete ? "" : "Fill every slot first")
        }
        .padding(.horizontal, Theme.Spacing.discGutter)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func canvas(_ images: [Int: UIImage], size: CGSize) -> CollageCanvas {
        CollageCanvas(layout: layout, images: images, paper: paper, caption: caption, size: size)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(FilmCatalog.withOriginal) { preset in
                        let isOn = preset.id == filmID
                        let isLocked = preset.isPro && !model.entitled
                        Button {
                            if isLocked { showsPaywall = true } else { filmID = preset.id }
                        } label: {
                            HStack(spacing: Theme.Spacing.xxs) {
                                if isLocked { Image(systemName: "lock.fill").font(.caption2) }
                                Text(preset.name)
                            }
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(isOn ? Theme.Darkroom.background : Theme.Darkroom.ink)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .frame(minHeight: 36)
                            .background(isOn ? Theme.Darkroom.ink : Theme.Darkroom.control, in: .capsule)
                            .frame(minHeight: Theme.Size.tap)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityValue(isLocked ? "Pro" : "")
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollIndicators(.hidden)

            HStack(spacing: Theme.Spacing.sm) {
                ForEach(CollagePaper.allCases) { option in
                    Button { paper = option } label: {
                        Circle()
                            .fill(option.color)
                            .frame(width: 28, height: 28)
                            .overlay(Circle().stroke(Theme.Darkroom.ink.opacity(0.25)))
                            .padding(3)
                            .overlay(Circle().stroke(option == paper ? Theme.Darkroom.accent : .clear, lineWidth: 2))
                            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("\(option.title) paper")
                    .accessibilityAddTraits(option == paper ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.Spacing.discGutter)

            TextField("Add a caption", text: $caption)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.Darkroom.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tap)
                .background(Theme.Darkroom.panel, in: .rect(cornerRadius: Theme.Radius.control))
                .padding(.horizontal, Theme.Spacing.gutter)
                .submitLabel(.done)
        }
        .padding(.bottom, Theme.Spacing.md)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func fitted(in size: CGSize) -> CGSize {
        let width = min(size.width, size.height * CollageLayout.aspect)
        return CGSize(width: width, height: width / CollageLayout.aspect)
    }

    private func load(_ item: PhotosPickerItem?) {
        guard let item, let slot = activeSlot else { return }
        pickerItem = nil
        Task {
            guard let source = await PickedPhoto.source(from: item) else {
                notice = Notice(title: "Could not open that photo", message: "Try another one.")
                return
            }
            sources[slot] = source
            // The film can change while the photo develops, so it is done again until the two agree.
            var film: String
            var image: UIImage?
            repeat {
                film = filmID
                image = await develop(source, film: film)
            } while film != filmID
            withAnimation(Motion.step) { images[slot] = image }
        }
    }

    /// The photos in the film now chosen. A newer choice cancels this one, so an old film never lands last.
    private func redevelopAll() async {
        guard filmID != developedFilm else { return }
        let film = filmID
        var developed = images
        for (slot, source) in sources {
            developed[slot] = await develop(source, film: film)
            if Task.isCancelled { return }
        }
        // A photo that came in meanwhile is already in this film.
        previousImages = images
        images.merge(developed) { $1 }
        developedFilm = film
        filmChanges += 1
    }

    private func develop(_ source: SourceImage, film: String) async -> UIImage? {
        await FilmEngine.shared.render(source, recipe: EditRecipe(presetID: film), maxPixel: 1400)
            .map { UIImage(cgImage: $0.cgImage) }
    }

    private func save() {
        isSaving = true
        let width: CGFloat = 1600
        let size = CGSize(width: width, height: width / CollageLayout.aspect)
        let renderer = ImageRenderer(
            content: canvas(images, size: size)
        )
        renderer.scale = 1
        guard let jpeg = renderer.uiImage?.jpegData(compressionQuality: 0.9) else {
            isSaving = false
            notice = Notice(title: "Could not make the collage", message: "Try again.")
            return
        }
        Task {
            defer { isSaving = false }
            do {
                let item = try await Darkroom.fileCollage(jpeg, in: context)
                studio.newPrints.insert(item.id)
                savedCount += 1
                studio.showToast("Collage saved to your roll")
                dismiss()
            } catch {
                notice = Notice(title: "Could not save", message: "There may not be enough space. Try again.")
            }
        }
    }
}
