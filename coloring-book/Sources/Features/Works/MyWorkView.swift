import SwiftData
import SwiftUI

/// Everything the person has colored, kept on the device. Tap a piece to keep coloring; the "…"
/// under it shares, renames, duplicates, marks it finished or deletes it.
struct MyWorkView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Artwork.updatedAt, order: .reverse) private var works: [Artwork]
    @Namespace private var underline
    @State private var filter = WorksFilter.all
    @State private var selected: Artwork?
    @State private var showsActions = false
    @State private var showsSettings = false
    @State private var asksName = false
    @State private var asksTitle = false
    @State private var confirmsDelete = false
    @State private var text = ""
    @State private var shared: SharedFile?
    @State private var notice: Notice?
    @State private var deletions = 0

    private var shown: [Artwork] {
        filter == .all ? works : works.filter(\.isFinished)
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                HStack {
                    Spacer()
                    CircleButton(systemImage: "ellipsis", label: "Settings") { showsSettings = true }
                }
                ProfileHeader(
                    works: works.count,
                    finished: works.filter(\.isFinished).count,
                    favorites: model.favorites.count
                ) {
                    text = model.profileName
                    asksName = true
                }
                tabs
                if shown.isEmpty {
                    empty
                } else {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                        ForEach(shown) { work in
                            WorkTile(work: work) {
                                model.canvasRequest = CanvasRequest(source: .work(work.id))
                            } onMore: {
                                selected = work
                                showsActions = true
                            }
                            .transition(reduceMotion ? .opacity : .scale(scale: 0.9).combined(with: .opacity))
                        }
                    }
                    .animation(Motion.step, value: shown.map(\.id))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: filter)
        .sensoryFeedback(.warning, trigger: deletions)
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .sheet(item: $shared) { file in ShareSheet(url: file.url) }
        .noticeAlert($notice)
        .confirmationDialog(selected?.title ?? "", isPresented: $showsActions, titleVisibility: .visible, presenting: selected) { work in
            Button("Keep coloring") { model.canvasRequest = CanvasRequest(source: .work(work.id)) }
            Button("Share") { share(work) }
            Button(work.isFinished ? "Mark as not finished" : "Mark as finished") {
                work.isFinished.toggle()
                try? context.save()
            }
            Button("Rename") {
                text = work.title
                asksTitle = true
            }
            Button("Duplicate") { duplicate(work) }
            Button("Delete", role: .destructive) { confirmsDelete = true }
        }
        .alert("Delete this piece?", isPresented: $confirmsDelete, presenting: selected) { work in
            Button("Delete", role: .destructive) { delete(work) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("It will be removed from this device. This cannot be undone.")
        }
        .alert("Your name", isPresented: $asksName) {
            TextField("Name", text: $text)
                .textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Save") { model.profileName = text.trimmingCharacters(in: .whitespaces) }
        } message: {
            Text("Shown on this screen only. It stays on your device.")
        }
        .alert("Rename", isPresented: $asksTitle) {
            TextField("Title", text: $text)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                let trimmed = text.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty {
                    selected?.title = trimmed
                    try? context.save()
                }
            }
        }
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            ForEach(WorksFilter.allCases) { item in
                Button {
                    withAnimation(Motion.step) { filter = item }
                } label: {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(item.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(filter == item ? Theme.accent : Theme.ink)
                        ZStack {
                            if filter == item {
                                Capsule()
                                    .fill(Theme.accent)
                                    .matchedGeometryEffect(id: "underline", in: underline)
                            }
                        }
                        .frame(height: 2)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(filter == item ? .isSelected : [])
            }
        }
    }

    /// One drawn object, one sentence, one action.
    private var empty: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(decorative: "empty-works")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
            VStack(spacing: Theme.Spacing.xs) {
                Text(filter == .all ? "Nothing colored yet" : "No finished pieces yet")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Text(filter == .all
                     ? "Pages you color are saved here on your device."
                     : "Close a page and choose Mark as finished to see it here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            PillButton(title: "Open the library", expands: false) { model.tab = .library }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.xl)
    }

    private func share(_ work: Artwork) {
        if let url = WorkRenderer.exportFile(for: work) {
            shared = SharedFile(url: url)
        } else {
            notice = Notice(title: "Could not share", message: "The picture could not be prepared. Open it and try from the canvas.")
        }
    }

    private func duplicate(_ work: Artwork) {
        if let copy = WorkRenderer.duplicate(work) {
            context.insert(copy)
            try? context.save()
        } else {
            notice = Notice(title: "Could not duplicate", message: "There may not be enough free space on this device.")
        }
    }

    private func delete(_ work: Artwork) {
        WorkStore.delete(id: work.id)
        context.delete(work)
        try? context.save()
        deletions += 1
    }
}
