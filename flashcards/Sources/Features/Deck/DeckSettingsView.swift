import SwiftData
import SwiftUI

struct DeckSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Bindable var deck: Deck
    let onDelete: () -> Void
    @State private var renaming = false
    @State private var moving = false
    @State private var importing = false
    @State private var confirmsDuplicate = false
    @State private var confirmsReset = false
    @State private var confirmsArchive = false
    @State private var confirmsDelete = false
    @State private var notice: Notice?
    @State private var toast: ToastMessage?

    var body: some View {
        NavigationStack {
            Form {
                Section("Learning") {
                    NavigationLink {
                        ScrollView { AlgorithmList(deck: deck).padding(Theme.Spacing.gutter) }
                            .background(Theme.background)
                            .navigationTitle("Learning algorithm")
                    } label: {
                        LabeledContent {
                            Text(deck.algorithm.title).foregroundStyle(Theme.accent)
                        } label: {
                            Label("Algorithm", systemImage: "brain.head.profile")
                        }
                    }
                    Toggle(isOn: $deck.shuffle) { Label("Shuffle cards", systemImage: "shuffle") }
                }

                Section {
                    Toggle(isOn: $deck.speakWholeCard) { Label("Speak whole card", systemImage: "speaker.wave.2") }
                    Toggle(isOn: $deck.autoplay) {
                        Label {
                            HStack(spacing: Theme.Spacing.xs) {
                                Text("Autoplay")
                                if !model.entitled { ProBadge() }
                            }
                        } icon: {
                            Image(systemName: "play.circle")
                        }
                    }
                    Picker(selection: $deck.frontLanguage) {
                        ForEach(SpeechLanguage.all) { Text($0.name).tag($0.id) }
                    } label: {
                        Label("Front language", systemImage: "rectangle.portrait")
                    }
                    Picker(selection: $deck.backLanguage) {
                        ForEach(SpeechLanguage.all) { Text($0.name).tag($0.id) }
                    } label: {
                        Label("Back language", systemImage: "rectangle.portrait.on.rectangle.portrait")
                    }
                } header: {
                    Text("Text-to-speech")
                } footer: {
                    Text("Voices run on your phone. Autoplay reads each side as it appears.")
                }

                Section("Card style") {
                    FlashcardFace(text: deck.cards.first?.front ?? "Bonjour", appearance: CardAppearance(deck: deck), minHeight: 140)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                        .animation(Motion.step, value: CardAppearance(deck: deck))
                    stylePicker
                    Picker("Font", selection: $deck.fontRaw) {
                        ForEach(CardFont.allCases) { font in
                            Text(font.isPro && !model.entitled ? "\(font.title) · Pro" : font.title).tag(font.rawValue)
                        }
                    }
                    Stepper("Text size: \(Int(deck.textSize))", value: $deck.textSize, in: 18...44, step: 2)
                    Picker("Alignment", selection: $deck.centered) {
                        Text("Center").tag(true)
                        Text("Leading").tag(false)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Cards") {
                    Button("Import cards (CSV)", systemImage: "square.and.arrow.down") { importing = true }
                    ShareLink(item: deck.export, preview: SharePreview(deck.name)) {
                        Label("Export (CSV)", systemImage: "square.and.arrow.up")
                    }
                }

                Section("Deck") {
                    Button("Rename", systemImage: "pencil") { renaming = true }
                    Button("Move to folder", systemImage: "folder") { moving = true }
                    Button("Duplicate", systemImage: "plus.square.on.square") { confirmsDuplicate = true }
                    Button("Reset progress", systemImage: "arrow.counterclockwise") { confirmsReset = true }
                    Button("Archive", systemImage: "archivebox") { confirmsArchive = true }
                    Button("Delete deck", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
            .tint(Theme.accent)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Deck settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .sheet(isPresented: $renaming) { DeckFormSheet(deck: deck) }
            .sheet(isPresented: $moving) { MoveDeckSheet(deck: deck) }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText]) { result in
                do {
                    let rows = try CardImporter.rows(from: try result.get())
                    CardImporter.add(rows, to: deck)
                    toast = ToastMessage(text: "\(rows.count) cards imported")
                } catch {
                    notice = Notice(title: "Nothing imported",
                                    message: "Use a CSV file with the front in the first column and the back in the second.")
                }
            }
            .confirmationDialog("Duplicate deck", isPresented: $confirmsDuplicate, titleVisibility: .visible) {
                Button("With progress") { duplicate(keepProgress: true) }
                Button("Without progress") { duplicate(keepProgress: false) }
            }
            .confirmationDialog("Reset progress?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset progress", role: .destructive) {
                    for card in deck.cards { card.resetProgress(algorithm: deck.algorithm) }
                    toast = ToastMessage(text: "Progress reset")
                }
            } message: {
                Text("Every card goes back to Not studied. Your cards stay.")
            }
            .confirmationDialog("Archive this deck?", isPresented: $confirmsArchive, titleVisibility: .visible) {
                Button("Archive") {
                    deck.isArchived = true
                    onDelete()
                }
            } message: {
                Text("It leaves Home. Restore it any time from the archive.")
            }
            .confirmationDialog("Delete this deck?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: onDelete)
            } message: {
                Text("\(deck.name) and its \(deck.cards.count) cards will be removed. This action is irreversible.")
            }
            .noticeAlert($notice)
            .toast($toast)
            .onChange(of: deck.autoplay) { _, on in
                // Turning a Pro option on without Pro opens the paywall instead.
                if on && !model.entitled {
                    deck.autoplay = false
                    router.showsPaywall = true
                }
            }
            .onChange(of: deck.fontRaw) { old, _ in
                if deck.font.isPro && !model.entitled {
                    deck.fontRaw = old
                    router.showsPaywall = true
                }
            }
        }
    }

    private var stylePicker: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(CardStyle.allCases) { style in
                let isSelected = deck.style == style
                Button {
                    if style.isPro && !model.entitled { router.showsPaywall = true } else { deck.style = style }
                } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(style.background)
                            .frame(height: 44)
                            .overlay {
                                Text("Aa").font(.headline).foregroundStyle(style.ink)
                                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 10)
                                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
                            }
                        HStack(spacing: 2) {
                            if style.isPro && !model.entitled { Image(systemName: "lock.fill").font(.system(size: 9)) }
                            Text(style.title)
                        }
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: deck.styleRaw)
        .haptic(.selection, trigger: deck.styleRaw)
    }

    private func duplicate(keepProgress: Bool) {
        guard model.entitled || context.liveDeckCount() < ProLimits.freeDecks else {
            router.showsPaywall = true
            return
        }
        _ = context.duplicate(deck, keepProgress: keepProgress)
        toast = ToastMessage(text: "Deck duplicated")
    }
}
