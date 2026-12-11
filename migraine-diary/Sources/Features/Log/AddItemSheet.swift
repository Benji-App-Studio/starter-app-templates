import SwiftData
import SwiftUI

/// Adds a custom item to one list: a name and a symbol from a small set.
struct AddItemSheet: View {
    let kind: ItemKind

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var symbol: String
    @FocusState private var focused: Bool

    private static let symbols = ["waveform.path", "bolt", "pills", "leaf", "heart", "drop", "flame", "moon",
                                  "sun.max", "cloud", "fork.knife", "cup.and.saucer", "figure.walk", "music.note",
                                  "book", "car", "house", "star"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 6)

    init(kind: ItemKind) {
        self.kind = kind
        _symbol = State(initialValue: kind.defaultSymbol)
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TextField("Name", text: $name)
                        .font(Theme.Typeface.body)
                        .focused($focused)
                        .submitLabel(.done)
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    Text("Symbol")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                        ForEach(Self.symbols, id: \.self) { option in
                            Button {
                                symbol = option
                            } label: {
                                Image(systemName: option)
                                    .font(Theme.Typeface.title3)
                                    .foregroundStyle(symbol == option ? Theme.onAccent : Theme.ink)
                                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                                    .background(symbol == option ? Theme.accent : Theme.surface,
                                                in: .rect(cornerRadius: Theme.Radius.small))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(option)
                            .accessibilityAddTraits(symbol == option ? .isSelected : [])
                        }
                    }
                    .motion(Motion.quick, value: symbol)
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Add a \(kind.singular)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", action: add).disabled(trimmed.isEmpty)
                }
            }
            .sensoryFeedback(.selection, trigger: symbol)
            .onAppear { focused = true }
        }
        .presentationDetents([.medium, .large])
    }

    private func add() {
        let raw = kind.rawValue
        let count = (try? context.fetchCount(FetchDescriptor<DiaryItem>(predicate: #Predicate { $0.kindRaw == raw }))) ?? 0
        context.insert(DiaryItem(uid: "custom.\(UUID().uuidString)", kind: kind, name: trimmed, symbol: symbol,
                                 order: count, custom: true))
        try? context.save()
        dismiss()
    }
}
