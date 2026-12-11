import SwiftData
import SwiftUI

/// The darkroom editor: the photo on top, one tool panel below, the tool row at the bottom. Hold
/// the photo to see the original. Saving develops it into the roll at full size.
struct EditorView: View {
    let request: EditorRequest

    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var editor: EditorModel
    @State private var tool = EditorTool.films
    @State private var showsOriginal = false
    @State private var isSaving = false
    @State private var showsPaywall = false
    @State private var savedCount = 0
    @State private var notice: Notice?

    init(request: EditorRequest) {
        self.request = request
        _editor = State(initialValue: EditorModel(source: request.source, recipe: request.recipe))
    }

    private var needsPro: Bool { editor.recipe.needsPro && !model.entitled }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            preview
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
            ZStack {
                panel
                    .id(tool)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(height: 148)
            .animation(Motion.step, value: tool)
            toolRow
        }
        .background(Theme.Darkroom.background)
        .environment(\.colorScheme, .dark)
        .task { await editor.start() }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
                .environment(model)
                .environment(store)
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { showsPaywall = false }
        }
        .sensoryFeedback(.selection, trigger: tool)
        .sensoryFeedback(.selection, trigger: editor.recipe.presetID)
        .sensoryFeedback(.success, trigger: savedCount)
        .noticeAlert($notice)
    }

    // MARK: - Parts

    private var topBar: some View {
        HStack {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .font(.title3)
                .foregroundStyle(Theme.Darkroom.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            Spacer()
            Text(editor.recipe.preset.name)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.Darkroom.ink)
                .contentTransition(.opacity)
                .animation(Motion.quick, value: editor.recipe.presetID)
            Spacer()
            Button(action: save) {
                HStack(spacing: Theme.Spacing.xxs) {
                    if isSaving {
                        ProgressView().tint(Theme.Darkroom.background)
                    } else {
                        if needsPro { Image(systemName: "lock.fill").font(.caption) }
                        Text("Save")
                    }
                }
                .font(.headline)
                .foregroundStyle(Theme.Darkroom.background)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minWidth: 72, minHeight: 36)
                .background(Theme.Darkroom.accent, in: .capsule)
                .frame(minHeight: Theme.Size.tap)
            }
            .buttonStyle(PressStyle())
            .disabled(isSaving || editor.preview == nil)
            .accessibilityLabel(needsPro ? "Save, needs Pro" : "Save")
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private var preview: some View {
        ZStack {
            if let image = showsOriginal ? editor.original : editor.preview {
                Image(decorative: image.cgImage, scale: 1)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: Theme.Radius.print))
            } else {
                ProgressView().tint(Theme.Darkroom.ink)
            }
            if showsOriginal {
                Text("Original")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.Darkroom.ink)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(.black.opacity(0.55), in: .capsule)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: 0.12, perform: {}, onPressingChanged: { showsOriginal = $0 })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Photo with \(editor.recipe.preset.name)")
        .accessibilityHint("Touch and hold to see the original")
    }

    @ViewBuilder
    private var panel: some View {
        @Bindable var editor = editor
        switch tool {
        case .films:
            FilmStripPanel(recipe: $editor.recipe, thumbs: editor.filmThumbs, entitled: model.entitled)
        case .adjust:
            AdjustPanel(adjust: $editor.recipe.adjust)
        case .light:
            LightPanel(recipe: $editor.recipe, entitled: model.entitled)
        case .frame:
            OptionChipsPanel(
                options: PhotoFrame.allCases, selection: $editor.recipe.frame,
                title: { $0.title }, symbol: { $0.symbol }, isLocked: { $0.isPro && !model.entitled }
            )
        case .crop:
            OptionChipsPanel(
                options: CropRatio.allCases, selection: $editor.recipe.crop,
                title: { $0.title }, symbol: { _ in nil }, isLocked: { _ in false }
            )
        case .mix:
            MixPanel(recipe: $editor.recipe, entitled: model.entitled) { showsPaywall = true }
        }
    }

    private var toolRow: some View {
        HStack(spacing: 0) {
            ForEach(EditorTool.allCases) { item in
                Button { tool = item } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: item.symbol).font(.body)
                        Text(item.title).font(Theme.Typeface.label)
                    }
                    .foregroundStyle(item == tool ? Theme.Darkroom.accent : Theme.Darkroom.secondary)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(item == tool ? .isSelected : [])
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.Darkroom.panel)
    }

    // MARK: - Save

    private func save() {
        if needsPro {
            showsPaywall = true
            return
        }
        isSaving = true
        let recipe = editor.recipe
        Task {
            defer { isSaving = false }
            do {
                if let item = request.item {
                    try await Darkroom.redevelop(item, source: request.source, recipe: recipe, in: context)
                } else {
                    try await Darkroom.develop(request.source, recipe: recipe, in: context)
                }
                savedCount += 1
                studio.showToast("Saved to your roll")
                dismiss()
            } catch {
                notice = Notice(title: "Could not save", message: "There may not be enough space. Try again.")
            }
        }
    }
}
