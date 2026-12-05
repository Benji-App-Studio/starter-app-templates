import SwiftUI

/// The app: Inbox, Timeline and Settings, with the round "+" floating above the tab bar on the
/// first two. The task sheet and the in-app paywall are presented from here.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Inbox", systemImage: "tray", value: AppTab.inbox) { InboxView() }
            Tab("Timeline", systemImage: "calendar.day.timeline.left", value: AppTab.timeline) { PlanView() }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) { SettingsView() }
        }
        .overlay(alignment: .bottomTrailing) {
            if model.tab != .settings {
                AddButton {
                    if model.tab == .inbox {
                        model.editor = .new(day: nil, start: nil)
                    } else {
                        model.newTask()
                    }
                }
                .padding(.trailing, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.fabLift)
                .ignoresSafeArea(.keyboard)
                .transition(reduceMotion ? .opacity : .scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .animation(Motion.quick, value: model.tab)
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.editor) { target in
            TaskEditorView(target: target)
        }
        .sheet(isPresented: $model.showsPaywall) {
            PaywallView(isSheet: true) { model.showsPaywall = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.showsPaywall = false }
        }
    }
}
