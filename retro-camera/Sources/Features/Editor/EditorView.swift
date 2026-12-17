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
    @State private var focus: EditorFocus?
    /// The recipe when the ruler opened, so ✕ can put it back.
    @State private var focusStart: EditRecipe?
    @State private var namingMix = false
    @State private var showsOriginal = false
    @State private var isSaving = false
    @State private var showsPaywall = false
    @State private var savedCount = 0
    @State private var mixCount = 0
    @State private var notice: Notice?
    @State private var toast: String?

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
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xs)
            ZStack {
                if let focus {
                    focusPanel(focus)
                        .transition(.opacity)
                } else {
                    VStack(spacing: 0) {
                        ZStack {
                            panel
                                .id(tool)
                                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                        }
                        .frame(height: 132, alignment: .top)
                        toolRow
                    }
                    .transition(.opacity)
                }
            }
            .animation(Motion.step, value: tool)
            .animation(Motion.step, value: focus)
        }
        .background(Theme.Darkroom.background)
        .overlay {
            if namingMix {
                ZStack {
                    Color.black.opacity(0.55)
                        .ignoresSafeArea()
                        .onTapGesture { namingMix = false }
                    SaveMixCard(preview: editor.preview, suggestedName: editor.recipe.preset.name,
                                onCancel: { namingMix = false }, onSave: saveMix)
                }
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: namingMix)
        .overlay(alignment: .top) {
            if let toast {
                ToastBanner(text: toast)
                    .padding(.top, Theme.Size.tap + Theme.Spacing.xs)
                    .transition(.opacity)
                    .task(id: toast) {
                        try? await Task.sleep(for: .seconds(2))
                        self.toast = nil
                    }
            }
        }
        .animation(Motion.step, value: toast)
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
        .sensoryFeedback(.success, trigger: mixCount)
        .noticeAlert($notice)
    }

    // MARK: - Parts

    private var topBar: some View {
        HStack {
            Button("Close", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.Darkroom.ink)
                .frame(width: 36, height: 36)
                .background(Theme.Darkroom.control, in: .circle)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            Spacer()
            Button(action: startMix) {
                Label {
                    Text("Save mix")
                } icon: {
                    Image(systemName: model.entitled ? "square.stack.3d.up" : "lock.fill")
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.Darkroom.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 36)
                .overlay(Capsule().strokeBorder(Theme.Darkroom.accent, lineWidth: 1.5))
                .frame(minHeight: Theme.Size.tap)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(model.entitled ? "Save as a mix" : "Save as a mix, needs Pro")
            Spacer()
            Button(action: save) {
                ZStack {
                    if isSaving {
                        ProgressView().tint(Theme.Darkroom.paperInk)
                    } else {
                        Image(systemName: "arrow.down.to.line")
                            .font(.body.weight(.bold))
                            .foregroundStyle(Theme.Darkroom.paperInk)
                    }
                }
                .frame(width: 36, height: 36)
                .background(Theme.Darkroom.paper, in: .circle)
                .overlay(alignment: .topTrailing) {
                    if needsPro { ProBadge().scaleEffect(0.75).offset(x: 5, y: -5) }
                }
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            }
            .buttonStyle(PressStyle())
            .disabled(isSaving || editor.preview == nil)
            .accessibilityLabel(needsPro ? "Save to roll, needs Pro" : "Save to roll")
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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
        .overlay(alignment: .bottom) {
            if tool == .films && focus == nil && !showsOriginal {
                filmLine
            }
        }
    }

    /// Over the foot of the photo: no film, the film's name, and a heart to keep it in Films.
    private var filmLine: some View {
        let film = editor.recipe.preset
        let isOriginal = film.id == FilmCatalog.original.id
        return HStack {
            Button("No film", systemImage: "circle.slash") {
                editor.recipe.presetID = FilmCatalog.original.id
            }
            .labelStyle(.iconOnly)
            .font(.title3)
            .opacity(isOriginal ? 0.4 : 1)
            .disabled(isOriginal)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            Spacer()
            Text(film.name)
                .font(.system(.title2, design: .serif, weight: .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.opacity)
                .animation(Motion.quick, value: film.id)
            Spacer()
            Button(model.isFavorite(film.id) ? "Remove from loved films" : "Love this film",
                   systemImage: model.isFavorite(film.id) ? "heart.fill" : "heart") {
                model.toggleFavorite(film.id)
            }
            .labelStyle(.iconOnly)
            .font(.title3)
            .contentTransition(.symbolEffect(.replace))
            .opacity(isOriginal ? 0 : 1)
            .disabled(isOriginal)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
        .foregroundStyle(Theme.Darkroom.paper)
        .shadow(color: .black.opacity(0.6), radius: 6)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    @ViewBuilder
    private var panel: some View {
        @Bindable var editor = editor
        switch tool {
        case .films:
            FilmStripPanel(recipe: $editor.recipe, thumbs: editor.filmThumbs, entitled: model.entitled) {
                open(.strength)
            }
        case .adjust:
            AdjustPanel(adjust: editor.recipe.adjust) { open(.adjust($0)) }
        case .light:
            LightPanel(recipe: $editor.recipe, entitled: model.entitled) { open(.lightAmount) }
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
            MixPanel(recipe: $editor.recipe, thumbSource: editor.thumbSource, entitled: model.entitled, onSave: startMix)
        }
    }

    private func focusPanel(_ focus: EditorFocus) -> some View {
        @Bindable var editor = editor
        return VStack(spacing: Theme.Spacing.sm) {
            RulerSlider(title: focus.title, value: $editor.recipe[dynamicMember: focus.keyPath], range: focus.range)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.top, Theme.Spacing.sm)
            HStack {
                Button("Cancel", systemImage: "xmark") { close(keep: false) }
                    .labelStyle(.iconOnly)
                    .frame(width: 52, height: 52)
                Spacer()
                Button("Reset") { editor.recipe[keyPath: focus.keyPath] = focus == .strength ? 1 : (focus == .lightAmount ? 0.6 : 0) }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.Darkroom.secondary)
                    .frame(minHeight: Theme.Size.tap)
                Spacer()
                Button("Done", systemImage: "checkmark") { close(keep: true) }
                    .labelStyle(.iconOnly)
                    .frame(width: 52, height: 52)
            }
            .font(.title3.weight(.semibold))
            .foregroundStyle(Theme.Darkroom.ink)
            .padding(.horizontal, Theme.Spacing.xs)
            .background(Theme.Darkroom.panel)
        }
    }

    private var toolRow: some View {
        HStack(spacing: 0) {
            ForEach(EditorTool.allCases) { item in
                Button { tool = item } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 20, weight: .regular))
                            .frame(height: 26)
                            .overlay(alignment: .topTrailing) {
                                if isInUse(item) {
                                    Circle()
                                        .fill(Theme.Darkroom.accent)
                                        .frame(width: 7, height: 7)
                                        .offset(x: 7, y: -3)
                                }
                            }
                        Text(item.title)
                            .font(Theme.Typeface.label)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(item == tool ? Theme.Darkroom.ink : Theme.Darkroom.secondary.opacity(0.75))
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityValue(isInUse(item) ? "In use" : "")
                .accessibilityAddTraits(item == tool ? .isSelected : [])
            }
        }
        .padding(.horizontal, Theme.Spacing.xxs)
        .padding(.top, Theme.Spacing.xxs)
        .background(Theme.Darkroom.panel)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func isInUse(_ item: EditorTool) -> Bool {
        let recipe = editor.recipe
        switch item {
        case .films: return recipe.presetID != FilmCatalog.original.id
        case .adjust: return !recipe.adjust.isNeutral
        case .light: return recipe.light != .none
        case .frame: return recipe.frame != .none
        case .crop: return recipe.crop != .original
        case .mix: return false
        }
    }

    // MARK: - Ruler

    private func open(_ next: EditorFocus) {
        focusStart = editor.recipe
        focus = next
    }

    private func close(keep: Bool) {
        if !keep, let focusStart { editor.recipe = focusStart }
        focusStart = nil
        focus = nil
    }

    // MARK: - Mix

    private func startMix() {
        guard model.entitled else {
            showsPaywall = true
            return
        }
        namingMix = true
    }

    private func saveMix(_ name: String) {
        context.insert(Mix(name: name, recipe: editor.recipe))
        try? context.save()
        namingMix = false
        mixCount += 1
        toast = "Mix saved: \(name)"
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
