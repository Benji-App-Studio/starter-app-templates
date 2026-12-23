import SwiftUI

/// A list pushed inside a log sheet: a "+ Add …" field on top, then every item with a plus that turns
/// into a check. Typing filters the list and offers to add what was typed. Picks apply as they are made.
struct PickList: View {
    let title: String
    let tint: Color
    /// "Add Food", "Add Medication".
    let addPrompt: String
    /// The caption over the list: "Foods", "Vaccines".
    let section: String
    let items: [PickItem]
    @Binding var selection: [String]
    var footnote: String?
    @State private var query = ""
    @FocusState private var typing: Bool

    private var trimmed: String { query.trimmingCharacters(in: .whitespaces) }

    /// The given items plus anything picked earlier that isn't one of them (typed in by hand).
    private var allItems: [PickItem] {
        let typed = selection.filter { name in !items.contains { $0.name == name } }.map { PickItem(name: $0) }
        return typed + items
    }

    private var shown: [PickItem] {
        trimmed.isEmpty ? allItems : allItems.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    private var canAddTyped: Bool {
        !trimmed.isEmpty && !allItems.contains { $0.name.caseInsensitiveCompare(trimmed) == .orderedSame }
    }

    var body: some View {
        VStack(spacing: 0) {
            LogPushHeader(title: title, tint: tint)
            ScrollView {
                LazyVStack(spacing: 0) {
                    searchField
                    if canAddTyped {
                        row(title: "Add \u{201C}\(trimmed)\u{201D}", detail: nil, icon: nil, isOn: false, serif: false) { addTyped() }
                        hairline
                    }
                    if !shown.isEmpty {
                        Text(section)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(Theme.background)
                            .accessibilityAddTraits(.isHeader)
                        hairline
                    }
                    ForEach(shown) { item in
                        let isOn = selection.contains(item.name)
                        row(title: item.name, detail: item.detail, icon: item.icon, isOn: isOn, serif: true) { toggle(item.name) }
                            .accessibilityAddTraits(isOn ? .isSelected : [])
                        hairline
                    }
                    if let footnote {
                        Text(footnote)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Theme.Spacing.lg)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .sensoryFeedback(.selection, trigger: selection)
        .animation(Motion.quick, value: canAddTyped)
    }

    private var searchField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "plus")
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.ink)
                .accessibilityHidden(true)
            TextField(addPrompt, text: $query)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .focused($typing)
                .submitLabel(.done)
                .autocorrectionDisabled()
                .onSubmit(addTyped)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                }
                .accessibilityLabel("Clear")
            }
        }
        .padding(.leading, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.minTap)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.field + 2))
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.surface)
    }

    private var hairline: some View {
        Rectangle().fill(Theme.hairline).frame(height: 1)
    }

    private func row(title: String, detail: String?, icon: String?, isOn: Bool, serif: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let icon { ArtIcon(name: icon, size: Theme.Size.rowIcon) }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(serif ? Theme.Typeface.rowLabel : Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: isOn ? "checkmark.circle.fill" : "plus.circle")
                    .font(.title2.weight(.light))
                    .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
            .background(Theme.surface)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func toggle(_ name: String) {
        if let index = selection.firstIndex(of: name) { selection.remove(at: index) } else { selection.append(name) }
    }

    private func addTyped() {
        let name = trimmed
        guard !name.isEmpty else { return }
        let existing = allItems.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }?.name ?? name
        if !selection.contains(existing) { selection.append(existing) }
        query = ""
    }
}
