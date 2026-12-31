import PhotosUI
import SwiftData
import SwiftUI

/// Moments: a photo album of the dog. The first tile adds one; a tap opens a moment large, with
/// Delete. A long press offers Delete too. Both ask first.
struct MomentsGrid: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Moment.date, order: .reverse) private var moments: [Moment]
    @State private var item: PhotosPickerItem?
    @State private var picks = false
    @State private var picked: PickedPhoto?
    @State private var deleted = 0
    @State private var viewing: Moment?
    /// Deleted after the viewer has closed, or from the long-press menu after the prompt.
    @State private var pendingDelete: Moment?
    @State private var confirming: Moment?
    @State private var notice: Notice?

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: Theme.Spacing.xs)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                Button { picks = true } label: {
                    // A clear square first, as in `MomentTile`, so this tile is as large as a photo.
                    // (A square made from the label alone shrinks to the label.)
                    Color.clear
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            VStack(spacing: Theme.Spacing.xs) {
                                Image(systemName: "plus")
                                    .font(.title2.weight(.semibold))
                                Text("Add moment")
                                    .font(Theme.Typeface.small.weight(.semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, Theme.Spacing.xs)
                        }
                        .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.small))
                        .contentShape(.rect(cornerRadius: Theme.Radius.small))
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Add a moment")
                ForEach(moments) { moment in
                    Button { viewing = moment } label: {
                        // The photo fills past the square before the clip, so the tap area is set here.
                        MomentTile(moment: moment)
                            .contentShape(.rect(cornerRadius: Theme.Radius.small))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityHint("Opens the photo")
                    .contextMenu {
                        Button("Delete", systemImage: "trash", role: .destructive) { confirming = moment }
                    }
                }
            }
            if moments.isEmpty {
                EmptyState(pose: .phone, title: "No moments yet", message: "Keep the good days here: walks, naps and new tricks.")
                    .card()
            }
        }
        .motion(Motion.unfold, value: moments.count)
        .photosPicker(isPresented: $picks, selection: $item, matching: .images)
        .sheet(item: $picked) { photo in MomentComposer(photo: photo.data) }
        .sheet(item: $viewing, onDismiss: {
            if let moment = pendingDelete { remove(moment) }
            pendingDelete = nil
        }) { moment in
            MomentViewer(photo: moment.photo, caption: moment.caption, date: moment.date) {
                pendingDelete = moment
                viewing = nil
            }
        }
        .confirmationDialog("Delete this moment?", isPresented: isConfirming,
                            titleVisibility: .visible, presenting: confirming) { moment in
            Button("Delete", role: .destructive) { remove(moment) }
            Button("Keep", role: .cancel) {}
        } message: { _ in
            Text("The photo leaves the app. It stays in your photo library.")
        }
        .noticeAlert($notice)
        .sensoryFeedback(.impact(weight: .light), trigger: deleted)
        .onChange(of: item) { _, value in
            guard let value else { return }
            Task {
                if let data = await PhotoData.load(value, maxSide: 1600) { picked = PickedPhoto(data: data) } else { notice = PhotoData.failed }
                item = nil
            }
        }
    }

    private var isConfirming: Binding<Bool> { Binding { confirming != nil } set: { if !$0 { confirming = nil } } }

    private func remove(_ moment: Moment) {
        context.delete(moment)
        try? context.save()
        deleted += 1
    }
}
