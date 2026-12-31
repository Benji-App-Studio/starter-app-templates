import SwiftData
import SwiftUI

/// Add a walk by hand, or edit one: the name as a large field, then start time, duration and
/// distance as rows that each open a wheel on a bottom card, and Save walk at the bottom.
struct WalkEditor: View {
    let walk: Walk?

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name = WalkFormat.name(for: .now)
    @State private var startedAt = Date.now.addingTimeInterval(-1800)
    @State private var minutes = 30
    /// Tenths of a kilometre or mile.
    @State private var tenths = 20
    @State private var saved = 0
    @State private var picking: WalkField?

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }
    private var unitMeters: Double { model.usesKilometres ? 1000 : 1609.344 }

    var body: some View {
        VStack(spacing: 0) {
            EditorHeader(title: walk == nil ? "Add a walk" : "Edit walk", onClose: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    TextField("Walk name", text: $name)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .submitLabel(.done)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .card()
                    RowCard {
                        ValueRow(title: WalkField.start.title,
                                 value: startedAt.formatted(.dateTime.weekday(.abbreviated).hour().minute())) { picking = .start }
                        ValueRow(title: WalkField.duration.title, value: "\(minutes) min") { picking = .duration }
                        ValueRow(title: WalkField.distance.title, value: distanceText(tenths)) { picking = .distance }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: "Save walk", isEnabled: !trimmed.isEmpty, action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.xs)
                    .background(Theme.background)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.accent)
        .sheet(item: $picking) { field in
            VStack(spacing: Theme.Spacing.md) {
                Text(field.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                picker(for: field)
                    .frame(maxHeight: Theme.Size.wheel)
                PrimaryButton(title: "Set \(field.title.lowercased())") { picking = nil }
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xs)
            .presentationDetents([.height(Theme.Size.wheelSheet)])
            .presentationBackground(Theme.surface)
            .presentationCornerRadius(Theme.Radius.card)
        }
        .onAppear(perform: load)
        .sensoryFeedback(.success, trigger: saved)
    }

    @ViewBuilder private func picker(for field: WalkField) -> some View {
        switch field {
        case .start:
            DatePicker("Start time", selection: $startedAt, in: ...Date.now)
                .datePickerStyle(.wheel)
                .labelsHidden()
        case .duration:
            Picker("Duration", selection: $minutes) {
                ForEach(1...max(300, minutes), id: \.self) { Text("\($0) min").tag($0) }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
        case .distance:
            Picker("Distance", selection: $tenths) {
                ForEach(0...max(300, tenths), id: \.self) { Text(distanceText($0)).tag($0) }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
        }
    }

    private func distanceText(_ tenths: Int) -> String {
        "\((Double(tenths) / 10).formatted(.number.precision(.fractionLength(1)))) \(model.usesKilometres ? "km" : "mi")"
    }

    private func load() {
        guard let walk else { return }
        name = walk.name
        startedAt = walk.startedAt
        minutes = max(1, walk.seconds / 60)
        tenths = Int((walk.meters / unitMeters * 10).rounded())
    }

    private func save() {
        let meters = Double(tenths) / 10 * unitMeters
        if let walk {
            walk.name = trimmed
            walk.startedAt = startedAt
            // The wheels show whole minutes and tenths: a live walk keeps its exact numbers unless they moved.
            if minutes != max(1, walk.seconds / 60) { walk.seconds = minutes * 60 }
            if tenths != Int((walk.meters / unitMeters * 10).rounded()) { walk.meters = meters }
        } else {
            context.insert(Walk(name: trimmed, startedAt: startedAt, seconds: minutes * 60, meters: meters))
        }
        // Saved at once: a new record has a temporary id until the first save, and a walk page
        // opened by that id fails when the id changes.
        try? context.save()
        saved += 1
        dismiss()
    }
}
