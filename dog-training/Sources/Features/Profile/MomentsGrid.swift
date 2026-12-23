import PhotosUI
import SwiftData
import SwiftUI

/// Moments: a photo album of the dog. The first tile adds one; long press to delete.
struct MomentsGrid: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Moment.date, order: .reverse) private var moments: [Moment]
    @State private var item: PhotosPickerItem?
    @State private var picks = false
    @State private var picked: PickedPhoto?
    @State private var deleted = 0

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: Theme.Spacing.xs)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                Button { picks = true } label: {
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "plus")
                            .font(.title2.weight(.semibold))
                        Text("Add moment")
                            .font(Theme.Typeface.small.weight(.semibold))
                    }
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fit)
                    .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.small))
                }
                .buttonStyle(PressStyle())
                ForEach(moments) { moment in
                    MomentTile(moment: moment)
                        .contextMenu {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                context.delete(moment)
                                deleted += 1
                            }
                        }
                }
            }
            if moments.isEmpty {
                EmptyState(pose: .phone, title: "No moments yet", message: "Keep the good days here: walks, naps and new tricks.")
            }
        }
        .photosPicker(isPresented: $picks, selection: $item, matching: .images)
        .sheet(item: $picked) { photo in MomentComposer(photo: photo.data) }
        .sensoryFeedback(.impact(weight: .light), trigger: deleted)
        .onChange(of: item) { _, value in
            guard let value else { return }
            Task {
                if let data = await PhotoData.load(value, maxSide: 1600) { picked = PickedPhoto(data: data) }
                item = nil
            }
        }
    }
}
