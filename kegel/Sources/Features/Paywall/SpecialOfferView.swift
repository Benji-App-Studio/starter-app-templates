import SwiftUI

/// The one-time offer shown when the paywall is closed: 60% off the yearly plan while a fifteen
/// minute countdown runs. Always dark, over the ember-lit art.
struct SpecialOfferView: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var plan: Plan? { store.plan(.yearlyOffer) }

    var body: some View {
        ZStack {
            background
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(OfferConfig.title)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                        Text("\(OfferConfig.percentOff)% Off")
                            .font(Theme.Typeface.display.weight(.black))
                            .foregroundStyle(Theme.accent)
                    }
                    .multilineTextAlignment(.center)
                    countdown
                    Text(OfferConfig.pitch)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    priceBox
                    if typeSize.isAccessibilitySize { fineprint }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                // A pinned strip for the X; the page darkens under it so text never runs beneath.
                HStack {
                    Spacer()
                    closeButton
                }
                .frame(height: Theme.Size.tapTarget)
                .background {
                    LinearGradient(colors: [Theme.stage, Theme.stage.opacity(0)], startPoint: UnitPoint(x: 0.5, y: 0.6),
                                   endPoint: .bottom)
                        .padding(.bottom, -Theme.Size.fade)
                        .ignoresSafeArea(edges: .top)
                        .allowsHitTesting(false)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xs) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let live = model.offerDeadline.map { context.date < $0 } ?? true
                    PrimaryButton(title: live ? "Continue" : "Offer ended", isLoading: store.isWorking,
                                  isEnabled: plan != nil && live, action: purchase)
                }
                if !typeSize.isAccessibilitySize { fineprint }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background {
                // Fades in above the button so the art runs under the footer without a hard edge.
                LinearGradient(colors: [Theme.stage.opacity(0), Theme.stage.opacity(0.92)],
                               startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.4))
                    .padding(.top, -Theme.Spacing.xl)
                    .ignoresSafeArea(edges: .bottom)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .environment(\.colorScheme, .dark)
        .noticeAlert($notice)
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .onAppear { model.startOfferIfNeeded() }
    }

    /// The billing line and legal links: pinned under the button normally, at the end of the
    /// scroll at accessibility sizes so the pinned footer stays short.
    private var fineprint: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(OfferConfig.footnote)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            LegalLinks(onRestore: restore)
        }
    }

    private var background: some View {
        Theme.stage
            .overlay {
                Image(decorative: "artOffer")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.75)
            }
            .overlay {
                LinearGradient(colors: [Theme.stage.opacity(0.2), Theme.stage.opacity(0.85)],
                               startPoint: .top, endPoint: .bottom)
            }
            .clipped()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private var countdown: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = max(0, Int((model.offerDeadline ?? context.date.addingTimeInterval(OfferConfig.duration))
                .timeIntervalSince(context.date)))
            HStack(spacing: Theme.Spacing.sm) {
                CountdownBox(value: left / 60, unit: "min")
                Text(":")
                    .font(Theme.Typeface.counter)
                    .foregroundStyle(Theme.ink)
                    .accessibilityHidden(true)
                CountdownBox(value: left % 60, unit: "sec")
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Offer ends in \(left / 60) minutes \(left % 60) seconds")
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private var priceBox: some View {
        let stacked = typeSize.isAccessibilitySize
        return (stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
                        : AnyLayout(HStackLayout())) {
            Text(OfferConfig.planTitle)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if !stacked { Spacer() }
            VStack(alignment: stacked ? .leading : .trailing, spacing: Theme.Spacing.xxs) {
                if let plan {
                    Text(plan.formatted(OfferConfig.regularPrice(for: plan.price)))
                        .font(Theme.Typeface.callout)
                        .strikethrough()
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                } else {
                    Text("$00.00").font(Theme.Typeface.title2).redacted(reason: .placeholder)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(Theme.stage.opacity(0.82), in: .rect(cornerRadius: Theme.Radius.row))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.row)
                .strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
        }
        .overlay(alignment: .topLeading) {
            Text("Save \(OfferConfig.percentOff)%")
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xxs / 2)
                .background(Theme.accent, in: .capsule)
                .offset(x: Theme.Spacing.md, y: -Theme.Spacing.xs - 2)
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.well.opacity(0.8), in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .padding(.trailing, Theme.Spacing.sm)
        .accessibilityLabel("Close")
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(.yearlyOffer) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
