import SwiftData
import SwiftUI

/// Settings › Drinks: every drink with a switch for Home's carousel, drag to reorder, tap to edit,
/// and Create drink at the bottom (Pro).
struct BeveragesView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Query(sort: \Beverage.order) private var beverages: [Beverage]
    @State private var editing: Beverage?
    @State private var creates = false
    @State private var showsPaywall = false

    var body: some View {
        List {
            Section {
                ForEach(beverages) { beverage in
                    row(beverage)
                }
                .onMove(perform: move)
            } footer: {
                Text("Switched-on drinks appear on Home in this order. Drag to reorder.")
            }
            Section {
                Button {
                    if model.entitled { creates = true } else { showsPaywall = true }
                } label: {
                    Label("Create drink", systemImage: model.entitled ? "plus.circle.fill" : "lock.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accentInk)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Drinks")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { EditButton() }
        .sheet(item: $editing) { beverage in
            BeverageEditor(beverage: beverage, order: beverages.count)
        }
        .sheet(isPresented: $creates) {
            BeverageEditor(beverage: nil, order: beverages.count)
        }
        .haptic(.selection, trigger: beverages.filter(\.enabled).map(\.id), enabled: settings.haptics)
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
        }
    }

    private func row(_ beverage: Beverage) -> some View {
        let locked = !model.entitled && !beverage.free
        return HStack(spacing: Theme.Spacing.sm) {
            Button {
                if locked { showsPaywall = true } else { editing = beverage }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    CupIcon(style: beverage.cup, color: beverage.hex)
                        .frame(width: Theme.Size.rowCup + 6, height: Theme.Size.rowCup + 10)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(beverage.name).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                        Text("\(Volume.amount(beverage.sizeMl, in: settings.unit)) · \(beverage.hydration)% hydration")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    Spacer()
                    if locked {
                        Image(systemName: "lock.fill").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            Toggle(beverage.name, isOn: Bindable(beverage).enabled)
                .labelsHidden()
                .disabled(locked)
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ordered = beverages
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, beverage) in ordered.enumerated() { beverage.order = index }
        try? context.save()
    }
}
