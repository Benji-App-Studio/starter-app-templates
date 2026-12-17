import PhotosUI
import SwiftData
import SwiftUI

/// Building a collage: tap a slot to fill it, choose one film for every photo, a paper colour and
/// a caption. Saving renders the sheet at 1600 px wide and files it in the roll.
struct CollageEditorView: View {
    let layout: CollageLayout

    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var sources: [Int: SourceImage] = [:]
    @State private var images: [Int: UIImage] = [:]
    @State private var filmID = "honey200"
    @State private var paper: CollagePaper
    @State private var caption = ""
    @State private var activeSlot: Int?
    @State private var pickerShown = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var isSaving = false
    @State private var showsPaywall = false
    @State private var notice: Notice?
    @State private var savedCount = 0

    init(layout: CollageLayout, paper: CollagePaper = .cream) {
        self.layout = layout
        _paper = State(initialValue: paper)
    }

    private var isComplete: Bool { images.count == layout.slotCount }
    private var film: FilmPreset { FilmCatalog.preset(filmID) }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            GeometryReader { proxy in
                let size = fitted(in: proxy.size)
                ZStack(alignment: .topLeading) {
                    CollageCanvas(layout: layout, images: images, paper: paper, caption: caption, size: size)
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
                .shadow(color: .black.opacity(0.3), radius: 12, y: 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(Motion.step, value: paper)
            }
            .padding(Theme.Spacing.lg)
            controls
        }
        .background(Theme.Darkroom.background)
        .environment(\.colorScheme, .dark)
        .photosPicker(isPresented: $pickerShown, selection: $pickerItem, matching: .images)
        .onChange(of: pickerItem) { _, item in load(item) }
        .task(id: filmID) { await redevelopAll() }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
                .environment(model)
                .environment(store)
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
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .font(.title3)
                .foregroundStyle(Theme.Darkroom.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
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
            }
            .buttonStyle(PressStyle())
            .disabled(!isComplete || isSaving)
            .accessibilityHint(isComplete ? "" : "Fill every slot first")
        }
        .padding(.horizontal, Theme.Spacing.xs)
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
                            .frame(height: 36)
                            .background(isOn ? Theme.Darkroom.ink : Theme.Darkroom.control, in: .capsule)
                            .frame(minHeight: Theme.Size.tap)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityValue(isLocked ? "Pro" : "")
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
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
            .padding(.horizontal, Theme.Spacing.md)

            TextField("Add a caption", text: $caption)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.Darkroom.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(height: Theme.Size.tap)
                .background(Theme.Darkroom.panel, in: .rect(cornerRadius: Theme.Radius.control))
                .padding(.horizontal, Theme.Spacing.md)
                .submitLabel(.done)
        }
        .padding(.bottom, Theme.Spacing.md)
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
            images[slot] = await develop(source)
        }
    }

    private func redevelopAll() async {
        for (slot, source) in sources {
            images[slot] = await develop(source)
        }
    }

    private func develop(_ source: SourceImage) async -> UIImage? {
        guard let image = await FilmEngine.shared.render(source, recipe: EditRecipe(presetID: filmID), maxPixel: 1400) else {
            return nil
        }
        return UIImage(cgImage: image.cgImage)
    }

    private func save() {
        isSaving = true
        let width: CGFloat = 1600
        let size = CGSize(width: width, height: width / CollageLayout.aspect)
        let renderer = ImageRenderer(
            content: CollageCanvas(layout: layout, images: images, paper: paper, caption: caption, size: size)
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
                try await Darkroom.fileCollage(jpeg, in: context)
                savedCount += 1
                studio.showToast("Collage saved to your roll")
                dismiss()
            } catch {
                notice = Notice(title: "Could not save", message: "There may not be enough space. Try again.")
            }
        }
    }
}
