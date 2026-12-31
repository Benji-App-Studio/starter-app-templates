import SwiftUI

/// Duration, difficulty, props and body area. Apply shows how many classes match before you leave.
struct FiltersSheet: View {
    @Binding var filter: ClassFilter
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft = ClassFilter()

    private var matches: Int { Catalog.classes.filter { draft.matches($0, level: model.level) }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    group("Duration", columns: 3) {
                        ForEach(ClassLength.allCases) { length in
                            chip(length.title, detail: length.range, on: draft.lengths.contains(length)) {
                                toggle(&draft.lengths, length)
                            }
                        }
                    }
                    group("Difficulty", columns: 4) {
                        ForEach(1...4, id: \.self) { level in
                            let on = draft.difficulties.contains(level)
                            Button { toggle(&draft.difficulties, level) } label: {
                                Bolts(level: level)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: Theme.Size.optionHeight)
                                    .background(on ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.option))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: Theme.Radius.option)
                                            .strokeBorder(on ? Theme.accent : Theme.outline, lineWidth: on ? Theme.Stroke.selected : 1)
                                    }
                                    .contentShape(.rect(cornerRadius: Theme.Radius.option))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel("Difficulty \(level)")
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                    group("Props", columns: 3) {
                        ForEach(Equipment.allCases) { prop in
                            chip(prop.title, on: draft.equipment.contains(prop)) { toggle(&draft.equipment, prop) }
                        }
                    }
                    Text("No blocks or strap at home? Two thick books, a belt or a towel stand in for them.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .padding(.top, -Theme.Spacing.sm)
                    group("Focus", columns: 2) {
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
                PrimaryButton(title: matches == 0 ? "No classes match" : matches == 1 ? "Show 1 class" : "Show \(matches) classes", isEnabled: matches > 0) {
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

    /// A titled grid of equal boxes. At the largest text sizes the boxes stack in one column.
    private func group<Content: View>(_ title: String, columns: Int, @ViewBuilder content: () -> Content) -> some View {
        let count = typeSize.isAccessibilitySize ? 1 : columns
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: count),
                      spacing: Theme.Spacing.xs) {
                content()
            }
        }
    }

    private func chip(_ title: String, detail: String? = nil, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 0) {
                Text(title).font(Theme.Typeface.callout.weight(on ? .semibold : .regular))
                if let detail {
                    Text(detail).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                }
            }
            .foregroundStyle(on ? Theme.accent : Theme.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(on ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.option))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.option)
                    .strokeBorder(on ? Theme.accent : Theme.outline, lineWidth: on ? Theme.Stroke.selected : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.option))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func toggle<Value: Hashable>(_ set: inout Set<Value>, _ value: Value) {
        if set.contains(value) { set.remove(value) } else { set.insert(value) }
    }
}
