import Foundation

/// How answers become an outcome.
enum TestScoring {
    /// The total as a share of the maximum picks the first band it fits.
    case bands([TestBand])
    /// The option key chosen most often wins; ties go to the earlier outcome.
    case dominant
    /// Each pair of letters is a tug of war between likert questions keyed to either letter; the
    /// winning letters, joined, are the outcome id (e.g. "INFJ").
    case axes([(String, String)])
}
