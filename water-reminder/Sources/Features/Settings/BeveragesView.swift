import SwiftData
import SwiftUI

/// Settings › Drinks: CREATE A DRINK (Pro) on top, then every drink in capitals with its size and
/// hydration and a switch for Home's carousel. CHANGE ORDER turns on dragging; tap a drink to edit.
struct BeveragesView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Query(sort: \Beverage.order) private var beverages: [Beverage]
    @State private var editing: Beverage?
    @State private var creates = false
    @State private var showsPaywall = false

    @State private var editMode: EditMode = .inactive
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        List {
            Section {
                VStack(spacing: Theme.Spacing.md) {
                    PillButton(title: "CREATE A DRINK", systemImage: model.entitled ? "plus" : "lock.fill",
                               tint: Theme.accent, foreground: .white, expands: true) {
                        if model.entitled { creates = true } else { showsPaywall = true }
                    }
                    Text("Switch on the drinks you want on Home, or tap a drink to change its cup and size.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                    Button {
                        withAnimation(Motion.quick) { editMode = editMode.isEditing ? .inactive : .active }
                    } label: {
                        Label(editMode.isEditing ? "DONE ORDERING" : "CHANGE ORDER",
                              systemImage: editMode.isEditing ? "checkmark" : "arrow.up.arrow.down")
                            .font(Theme.Typeface.label)
                            .tracking(0.6)
                            .foregroundStyle(Theme.accentInk)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.closeButton)
                            .background(Theme.accentWash, in: .capsule)
                            .frame(minHeight: Theme.Size.hit)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            Section {
                ForEach(beverages) { beverage in
                    row(beverage)
                        .listRowBackground(Color.clear)
                }
                .onMove(perform: move)
            } header: {
                HStack(spacing: Theme.Spacing.xs) {
                    Text("DRINK")
                    Spacer()
                    if !typeSize.isAccessibilitySize {
                        Text("SIZE").frame(width: Theme.Size.sizeColumn, alignment: .trailing)
                        Text("HYDRATION").frame(width: Theme.Size.hydrationColumn, alignment: .trailing)
                        Color.clear.frame(width: Theme.Size.switchWidth, height: 1)
                    }
                }
                .font(Theme.Typeface.tinyLabel)
                .tracking(0.8)
                .foregroundStyle(Theme.quietInk)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.line)
            }
        }
        .listStyle(.plain)
        .environment(\.editMode, $editMode)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Drinks")
        .navigationBarTitleDisplayMode(.inline)
        .tint(Theme.accent)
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
        let size = Volume.amount(beverage.sizeMl, in: settings.unit)
        return HStack(spacing: Theme.Spacing.xs) {
            Button {
                if locked { showsPaywall = true } else { editing = beverage }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    CupIcon(style: beverage.cup, color: beverage.hex)
                        .frame(width: Theme.Size.rowCup + 6, height: Theme.Size.rowCup + 10)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Text(beverage.name.uppercased())
                                .font(Theme.Typeface.subheadline.weight(.heavy))
                                .tracking(0.4)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(2)
                                .minimumScaleFactor(Theme.Scale.line)
                            if locked {
                                Image(systemName: "lock.fill").font(Theme.Typeface.caption2).foregroundStyle(Theme.muted)
                            }
                        }
                        if beverage.caffeineMg > 0 {
                            Text("\(beverage.caffeineMg) mg caffeine")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.quietInk)
                        }
                        if typeSize.isAccessibilitySize {
                            Text("\(size) · \(beverage.hydration)% hydration")
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.accentInk)
                        }
                    }
                    Spacer(minLength: 0)
                    if !typeSize.isAccessibilitySize {
                        Text(size)
                            .foregroundStyle(Theme.accentInk)
                            .frame(width: Theme.Size.sizeColumn, alignment: .trailing)
                        Text("\(beverage.hydration)%")
                            .foregroundStyle(Theme.quietInk)
                            .frame(width: Theme.Size.hydrationColumn, alignment: .trailing)
                    }
                }
                .font(Theme.Typeface.headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.line)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(beverage.name), \(size), \(beverage.hydration)% hydration")
            if !editMode.isEditing {
                Toggle(beverage.name, isOn: Bindable(beverage).enabled)
                    .labelsHidden()
                    .disabled(locked)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ordered = beverages
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, beverage) in ordered.enumerated() { beverage.order = index }
        try? context.save()
    }
}
