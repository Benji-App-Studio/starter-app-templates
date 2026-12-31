import SwiftData
import SwiftUI

/// The darkroom editor: the photo on top, one tool panel below, the tool row at the bottom. Hold
/// the photo to see the original. Saving develops it into the roll at full size.
struct EditorView: View {
    let request: EditorRequest

    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var editor: EditorModel
    @State private var tool = EditorTool.films
    @State private var windsForward = true
    @State private var focus: EditorFocus?
    /// The recipe when the ruler opened, so ✕ can put it back.
    @State private var focusStart: EditRecipe?
    @State private var namingMix = false
    @State private var isSaving = false
    @State private var showsPaywall = false
    @State private var savedCount = 0
    @State private var mixCount = 0
    @State private var notice: Notice?
    @State private var toast: Toast?

    init(request: EditorRequest) {
        self.request = request
        _editor = State(initialValue: EditorModel(source: request.source, recipe: request.recipe))
    }

    private var needsPro: Bool { editor.recipe.needsPro && !model.entitled }

    var body: some View {
        VStack(spacing: 0) {
            EditorTopBar(entitled: model.entitled, needsPro: needsPro, isSaving: isSaving,
                         canSave: editor.preview != nil, hasChanges: editor.recipe != request.recipe,
                         isNew: request.item == nil, onClose: { dismiss() }, onSaveMix: startMix, onSave: save)
            EditorPhoto(editor: editor)
                .overlay {
                    // The line lies on the foot of the photo, whatever shape the photo has.
                    Color.clear
                        .aspectRatio(editor.preview?.aspect ?? 1, contentMode: .fit)
                        .overlay(alignment: .bottom) { filmLine }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
            tools
        }
        .background(Theme.Darkroom.background)
        .ignoresSafeArea(.keyboard)
        .overlay {
            if namingMix {
                Theme.Darkroom.scrim
                    .ignoresSafeArea()
                    .onTapGesture { namingMix = false }
                    .accessibilityHidden(true)
                    .transition(.opacity)
                SaveMixCard(preview: editor.preview, suggestedName: editor.recipe.preset.name,
                            onCancel: { namingMix = false }, onSave: saveMix)
                    .transition(Drawer(edge: .bottom, beyond: 400))
            }
        }
        .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: namingMix)
        .toast($toast, topPadding: Theme.Size.tap + Theme.Spacing.xs)
        .presentationBackground(Theme.Darkroom.background)
        .task { await editor.start() }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
                .appColorScheme(presenterScheme: .dark)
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

    @ViewBuilder
    private var filmLine: some View {
        if tool == .films && focus == nil && editor.preview != nil {
            let film = editor.recipe.preset
            FilmLine(film: film, isLoved: model.isFavorite(film.id),
                     onClear: { editor.recipe.presetID = FilmCatalog.original.id },
                     onLove: { model.toggleFavorite(film.id) })
        }
    }

    private var tools: some View {
        ZStack(alignment: .bottom) {
            if let focus {
                @Bindable var editor = editor
                RulerPanel(title: focus.title, value: $editor.recipe[dynamicMember: focus.keyPath],
                           range: focus.range, resetValue: focus.resetValue, onClose: closeRuler)
                    .transition(swap)
            } else {
                VStack(spacing: 0) {
                    ZStack {
                        panel
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .id(tool)
                            .transition(FilmAdvance(hasGap: false))
                    }
                    .frame(height: 132, alignment: .top)
                    .environment(\.windsForward, windsForward)
                    ToolRow(selected: tool, recipe: editor.recipe, onSelect: select)
                }
                .transition(swap)
            }
        }
        .frame(minHeight: 192, alignment: .bottom)
        .animation(Motion.panel, value: tool)
        .animation(Motion.drawer, value: focus)
    }

    /// The tools and the ruler share the bottom edge: one is down before the other comes up.
    private var swap: AsymmetricTransition<some Transition, some Transition> {
        AsymmetricTransition(insertion: Drawer(edge: .bottom).animation(Motion.drawerIn),
                             removal: Drawer(edge: .bottom).animation(Motion.drawerOut))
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
                title: { $0.title }, isLocked: { $0.isPro && !model.entitled }
            ) { Image(systemName: $0.symbol).font(.title3) }
        case .crop:
            OptionChipsPanel(
                options: CropRatio.allCases, selection: $editor.recipe.crop,
                title: { $0.title }, isLocked: { _ in false }
            ) { CropShape(ratio: $0) }
        case .mix:
            MixPanel(recipe: $editor.recipe, thumbSource: editor.thumbSource, entitled: model.entitled, onSave: startMix)
        }
    }

    // MARK: - Tools

    private func select(_ next: EditorTool) {
        windsForward = next.position > tool.position
        tool = next
    }

    private func open(_ next: EditorFocus) {
        focusStart = editor.recipe
        focus = next
    }

    private func closeRuler(keep: Bool) {
        if !keep, let focusStart { editor.recipe = focusStart }
        focusStart = nil
        focus = nil
    }

    // MARK: - Mix

    private func startMix() {
        if model.entitled { namingMix = true } else { showsPaywall = true }
    }

    private func saveMix(_ name: String) {
        namingMix = false
        let mix = Mix(name: name, recipe: editor.recipe)
        context.insert(mix)
        do {
            try context.save()
            mixCount += 1
            toast = Toast(text: "Mix saved: \(name)")
        } catch {
            context.delete(mix)
            notice = Notice(title: "Could not save the mix", message: "There may not be enough space. Try again.")
        }
    }

    // MARK: - Close and save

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
                    let item = try await Darkroom.develop(request.source, recipe: recipe, in: context)
                    studio.newPrints.insert(item.id)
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
