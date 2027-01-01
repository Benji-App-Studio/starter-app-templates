import SwiftData
import SwiftUI

/// Which cups stand on Today, in which order and how large they are.
struct MyDrinksView: View {
    let onLocked: (PaywallReason) -> Void
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Beverage.order) private var beverages: [Beverage]
    @State private var edited: Draft?

    private struct Draft: Identifiable {
        let id = UUID()
        let beverage: Beverage?
    }

    private var chosen: [Beverage] { beverages.filter(\.enabled) }
    private var others: [Beverage] { beverages.filter { !$0.enabled } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(chosen) { row($0) }
                        .onMove(perform: move)
                } header: {
                    header("On Today", "Hold and drag to change the order.")
                }
                Section {
                    ForEach(others) { row($0) }
                } header: {
                    header("Not on Today", nil)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.air)
            .navigationTitle("My drinks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("New drink", systemImage: "plus") {
                        if model.entitled { edited = Draft(beverage: nil) } else { onLocked(.ownDrinks) }
                    }
                }
            }
        }
        .presentationBackground(Theme.air)
        .presentationCornerRadius(34)
        .sheet(item: $edited) { draft in
            DrinkEditor(beverage: draft.beverage, order: (beverages.map(\.order).max() ?? 0) + 1)
        }
    }

    private func header(_ title: String, _ note: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
            if let note { Text(note).font(Theme.Typeface.small).foregroundStyle(Theme.secondary) }
        }
        .textCase(nil)
        .padding(.bottom, Theme.Spacing.xxs)
    }

    private func row(_ beverage: Beverage) -> some View {
        let isLocked = !(model.entitled || beverage.free || beverage.isCustom)
        return HStack(spacing: Theme.Spacing.sm) {
            Button {
                if isLocked { onLocked(.drinks) } else { toggle(beverage) }
            } label: {
                Image(systemName: isLocked ? "lock.fill" : beverage.enabled ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(beverage.enabled && !isLocked ? Theme.accent : Theme.secondary)
                    .frame(width: 36, height: Theme.Size.hit)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(beverage.name)
            .accessibilityValue(isLocked ? "With Pro" : beverage.enabled ? "On Today" : "Not on Today")
            Button {
                if isLocked { onLocked(.drinks) } else { edited = Draft(beverage: beverage) }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    CupIcon(style: beverage.cup, color: beverage.hex).frame(width: 30, height: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(beverage.name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Text("\(Volume.amount(beverage.sizeMl, in: settings.unit)), \(beverage.hydration)% water")
                            .font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Changes cup, size and colour")
        }
        .listRowBackground(Theme.card)
        .listRowSeparatorTint(Theme.line)
    }

    private func toggle(_ beverage: Beverage) {
        // One cup always stays, or Today has nothing to tap.
        guard !beverage.enabled || chosen.count > 1 else { return }
        withAnimation(Motion.quick) { beverage.enabled.toggle() }
        try? context.save()
    }

    private func move(from source: IndexSet, to target: Int) {
        var list = chosen
        list.move(fromOffsets: source, toOffset: target)
        for (index, beverage) in (list + others).enumerated() { beverage.order = index }
        try? context.save()
    }
}
