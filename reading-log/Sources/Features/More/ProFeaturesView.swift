import SwiftUI

/// "Pro Features": everything PRO adds, one illustrated card each, with Get Pro and Restore at the end.
struct ProFeaturesView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(PaywallConfig.slides) { slide in
                    HStack(spacing: Theme.Spacing.md) {
                        Image(art: slide.art)
                            .resizable()
                            .scaledToFit()
                            .padding(Theme.Spacing.xs)
                            .frame(width: Theme.Size.listArt, height: Theme.Size.listArt)
                            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(slide.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text(slide.text)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .card()
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                if model.entitled {
                    Label("PRO is active", systemImage: "checkmark.seal.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.forest)
                        .frame(minHeight: Theme.Size.primaryButton)
                } else {
                    PrimaryButton(title: "Get Pro") { model.presentPaywall() }
                    LinkButton(title: store.isWorking ? "Restoring…" : "Restore Purchases") {
                        Task { notice = await store.restore() }
                    }
                    .disabled(store.isWorking)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Pro Features")
        .navigationBarTitleDisplayMode(.inline)
        .noticeAlert($notice)
    }
}
