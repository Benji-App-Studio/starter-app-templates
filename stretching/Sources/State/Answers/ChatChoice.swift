import Foundation

/// An onboarding answer the coach offers as a pill. Each one is stored by its raw value.
protocol ChatChoice: CaseIterable, Hashable, Identifiable, RawRepresentable where RawValue == String {
    var title: String { get }
}

extension ChatChoice {
    var id: String { rawValue }
}
