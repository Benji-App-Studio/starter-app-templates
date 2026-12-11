import SwiftUI

/// Duration, difficulty, props and body area. Apply shows how many classes match before you leave.
struct FiltersSheet: View {
    @Binding var filter: ClassFilter
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ClassFilter()

    private var matches: Int { Catalog.classes.filter(draft.matches).count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    group("Duration") {
                        ForEach(ClassLength.allCases) { length in
                            chip(length.title, detail: length.range, on: draft.lengths.contains(length)) {
                                toggle(&draft.lengths, length)
                            }
                        }
                    }
                    group("Difficulty") {
                        ForEach(1...4, id: \.self) { level in
                            Button { toggle(&draft.difficulties, level) } label: {
                                Bolts(level: level)
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .frame(minHeight: Theme.Size.tapTarget)
                                    .background(draft.difficulties.contains(level) ? Theme.accentSoft : Theme.surface, in: .capsule)
                                    .overlay {
                                        Capsule().strokeBorder(draft.difficulties.contains(level) ? Theme.accent : Theme.hairline,
                                                               lineWidth: draft.difficulties.contains(level) ? Theme.Stroke.selected : 1)
                                    }
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel("Difficulty \(level)")
                            .accessibilityAddTraits(draft.difficulties.contains(level) ? .isSelected : [])
                        }
                    }
                    group("Props") {
                        ForEach(Equipment.allCases) { prop in
                            chip(prop.title, on: draft.equipment.contains(prop)) { toggle(&draft.equipment, prop) }
                        }
                    }
                    Text("Every class works without props. Books, a belt or a towel can stand in for blocks and straps.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .padding(.top, -Theme.Spacing.sm)
                    group("Focus") {
                        ForEach(BodyArea.allCases) { area in
                            chip(area.title, on: draft.areas.contains(area)) { toggle(&draft.areas, area) }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.quick, value: draft)
            }
            .background(Theme.background)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Clear") { draft = ClassFilter() }.disabled(!draft.isActive)
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: matches == 1 ? "Show 1 class" : "Show \(matches) classes", isEnabled: matches > 0) {
                    filter = draft
                    dismiss()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
            }
            .sensoryFeedback(.selection, trigger: draft)
        }
        .onAppear { draft = filter }
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            FlowLayout { content() }
        }
    }

    private func chip(_ title: String, detail: String? = nil, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 0) {
                Text(title).font(Theme.Typeface.callout.weight(.semibold))
                if let detail {
                    Text(detail).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(on ? Theme.accentSoft : Theme.surface, in: .capsule)
            .overlay {
                Capsule().strokeBorder(on ? Theme.accent : Theme.hairline, lineWidth: on ? Theme.Stroke.selected : 1)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func toggle<Value: Hashable>(_ set: inout Set<Value>, _ value: Value) {
        if set.contains(value) { set.remove(value) } else { set.insert(value) }
    }
}
