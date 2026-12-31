import SwiftUI

/// One page at a time, slid the way time goes: a later value comes from the right, an earlier one from
/// the left. The way is set one step before the pages change places, so the old page leaves correctly too.
struct TimePages<Value: Hashable & Comparable, Page: View>: View {
    let value: Value
    @ViewBuilder let page: (Value) -> Page
    @State private var shown: Value
    @State private var forward = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(value: Value, @ViewBuilder page: @escaping (Value) -> Page) {
        self.value = value
        self.page = page
        _shown = State(initialValue: value)
    }

    var body: some View {
        ZStack(alignment: .top) {
            page(shown)
                .id(shown)
                .transition(TimeSlide(forward: forward))
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion), value: shown)
        .onChange(of: value) { _, new in
            forward = new > shown
            Task { shown = new }
        }
    }
}
