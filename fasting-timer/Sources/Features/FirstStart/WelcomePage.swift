import SwiftUI

/// Pip waves from the kitchen table.
struct WelcomePage: View {
    /// The words leave upwards and the button downwards when this turns false.
    let isOn: Bool
    let layout: TableLayout
    let onStart: () -> Void

    var body: some View {
        ZStack {
            if isOn {
                words
                    .frame(maxHeight: .infinity, alignment: .top)
                    .transition(.move(edge: .top).combined(with: .opacity))
                MainButton(title: "Make my candle", action: onStart)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .transition(.offset(y: layout.foot))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...Theme.Typeface.limit)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, layout.safeTop + Theme.Spacing.xl)
        .padding(.bottom, layout.barLift + Theme.Spacing.sm)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("One candle for every fast")
                .font(Theme.Typeface.time)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .accessibilityAddTraits(.isHeader)
            Text("Light it after your last bite. When it is out, you eat.")
                .font(.title3)
                .foregroundStyle(Theme.onScene)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
