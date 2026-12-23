import SwiftUI

/// Pick the instrument, then its tuning. Standard tuning is free on every instrument; the other
/// tunings carry a Pro badge and open the plans.
struct InstrumentPickerSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var instrumentID = ""

    private var instrument: Instrument { InstrumentLibrary.instrument(id: instrumentID) }

    var body: some View {
        NavigationStack {
            List {
                Section("Instrument") {
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(InstrumentLibrary.all) { item in
                                instrumentChip(item)
                            }
                        }
                        .padding(.vertical, Theme.Spacing.xxs)
                    }
                    .scrollIndicators(.hidden)
                    .listRowInsets(EdgeInsets(top: Theme.Spacing.xs, leading: Theme.Spacing.md, bottom: Theme.Spacing.xs, trailing: Theme.Spacing.md))
                }
                Section("Tuning") {
                    ForEach(instrument.tunings) { tuning in
                        tuningRow(tuning)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Instrument & tuning")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear { instrumentID = model.instrumentID }
        .sensoryFeedback(.selection, trigger: instrumentID)
    }

    private func instrumentChip(_ item: Instrument) -> some View {
        let isSelected = item.id == instrumentID
        return Button {
            instrumentID = item.id
            if item.id != model.instrumentID { model.select(item) }
        } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(item.headstock)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.thumb + Theme.Spacing.lg)
                Text(item.name)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(width: Theme.Size.thumb + Theme.Spacing.section)
            .padding(Theme.Spacing.xs)
            .background(isSelected ? Theme.accentSoft : Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.small)
                    .stroke(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("instrument-\(item.id)")
    }

    private func tuningRow(_ tuning: Tuning) -> some View {
        let isSelected = model.instrumentID == instrument.id && model.tuningID == tuning.id
        let isOpen = model.canUse(tuning, of: instrument)
        return Button {
            guard isOpen else {
                dismiss()
                model.presentPaywall()
                return
            }
            if model.instrumentID != instrument.id { model.select(instrument) }
            model.tuningID = tuning.id
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(tuning.name)
                        .font(Theme.Typeface.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                    Text(tuning.summary)
                        .font(Theme.Typeface.caption.monospaced())
                        .foregroundStyle(Theme.muted)
                }
                Spacer(minLength: Theme.Spacing.xs)
                if !isOpen {
                    ProBadge()
                } else if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.accent)
                }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("tuning-\(tuning.id)")
    }
}
