import Foundation

/// The quiz in order: five personality questions, two pages of known commands,
/// two training goals, a page after each section, then the loader (which asks the dog's
/// role half way). `{name}` is the dog's name; `{app}` the app's. Keep the step ids: the plan and
/// the profile read them through `DogProfile`.
enum OnboardingConfig {
    static let ageOptions: [OnboardingOption] = [
        OnboardingOption(id: "puppy", title: "Younger than 6 months"),
        OnboardingOption(id: "young", title: "6 to 12 months"),
        OnboardingOption(id: "adolescent", title: "1 to 2 years"),
        OnboardingOption(id: "adult", title: "2 to 7 years"),
        OnboardingOption(id: "senior", title: "Over 7 years"),
    ]

    static let breeds = [
        "Mixed breed", "Labrador Retriever", "German Shepherd", "Golden Retriever", "American Pit Bull Terrier",
        "Dachshund", "French Bulldog", "Poodle", "Shih Tzu", "Goldendoodle", "Yorkshire Terrier", "Border Collie",
        "Chihuahua", "Beagle", "Boxer", "Cavalier King Charles Spaniel", "Cocker Spaniel", "Corgi", "Husky",
        "Jack Russell Terrier", "Maltese", "Miniature Schnauzer", "Pomeranian", "Pug", "Rottweiler", "Shiba Inu",
        "Staffordshire Bull Terrier", "Whippet",
    ]

    static let issueOptions: [OnboardingOption] = [
        OnboardingOption(id: "barking", title: "Barking"),
        OnboardingOption(id: "pulling", title: "Pulling on the leash"),
        OnboardingOption(id: "alone", title: "Worry when left alone"),
        OnboardingOption(id: "potty", title: "Potty accidents"),
        OnboardingOption(id: "chewing", title: "Chewing things"),
        OnboardingOption(id: "nipping", title: "Nipping and biting"),
        OnboardingOption(id: "jumping", title: "Jumping on people"),
        OnboardingOption(id: "recall", title: "Not coming when called"),
    ]

    static let roleOptions: [OnboardingOption] = [
        OnboardingOption(id: "friend", title: "Best friend", symbol: "hands.clap"),
        OnboardingOption(id: "kid", title: "Kid", symbol: "figure.and.child.holdinghands"),
        OnboardingOption(id: "family", title: "Family member", symbol: "house"),
        OnboardingOption(id: "guard", title: "Guard", symbol: "shield"),
    ]

    static let steps: [OnboardingStep] = [
        OnboardingStep(id: "welcome", title: "Start personalizing {app}",
                       subtitle: "Answer a few questions to tailor the app for you and your pup", pose: .welcome, kind: .welcome),
        OnboardingStep(id: DogProfile.Key.gender, title: "Your dog is:", section: .personality, pose: .sit, kind: .gender),
        OnboardingStep(id: DogProfile.Key.age, title: "Choose your dog's age:",
                       subtitle: "Puppies and older dogs start with different lessons", section: .personality, pose: .stand,
                       kind: .single(ageOptions)),
        OnboardingStep(id: DogProfile.Key.breed, title: "What breed is your dog?",
                       subtitle: "It goes on your dog's profile and passport", section: .personality, pose: .sitPretty, kind: .breed),
        OnboardingStep(id: DogProfile.Key.name, title: "What's your dog's name?",
                       subtitle: "You will see it all through {app}", section: .personality, pose: .name, kind: .name),
        OnboardingStep(id: DogProfile.Key.shelter, title: "Did you adopt {name} from a shelter?",
                       subtitle: "Adopted dogs get lessons on settling in first", section: .personality,
                       pose: .shelter, kind: .single([
                           OnboardingOption(id: "yes", title: "Yes"),
                           OnboardingOption(id: "no", title: "No"),
                       ])),
        OnboardingStep(id: "goodCompany", title: "{name} is in good company!", section: .personality, pose: .celebrate,
                       kind: .interstitial(.goodCompany)),
        OnboardingStep(id: DogProfile.Key.commandsBasic, title: "Which commands does {name} know?",
                       subtitle: "Mark all that your dog knows for sure", section: .commands, pose: .highFive,
                       kind: .chips(commandOptions(group: "basic"))),
        OnboardingStep(id: DogProfile.Key.commandsMore, title: "What about these?",
                       subtitle: "Mark all that your dog knows for sure", section: .commands, pose: .bow,
                       kind: .chips(commandOptions(group: "more"))),
        OnboardingStep(id: "progress", title: "Learn a little every day", section: .commands, pose: .fetch,
                       kind: .interstitial(.progress)),
        OnboardingStep(id: DogProfile.Key.issues, title: "Which behaviour would you like to work on?",
                       subtitle: "Choose all that apply", section: .goals, pose: .pulling, kind: .multi(issueOptions)),
        OnboardingStep(id: DogProfile.Key.dailyTime, title: "How much time a day can you spend training?",
                       section: .goals, pose: .bell, kind: .single([
                           OnboardingOption(id: "tiny", title: "Less than 5 min", subtitle: "1 lesson or command a day"),
                           OnboardingOption(id: "short", title: "5 to 10 min", subtitle: "2 lessons or commands a day"),
                           OnboardingOption(id: "medium", title: "10 to 20 min", subtitle: "3 lessons or commands a day"),
                           OnboardingOption(id: "long", title: "More than 20 min", subtitle: "4 lessons or commands a day"),
                       ])),
        OnboardingStep(id: "almostReady", title: "{name}'s training plan is almost ready", section: .goals, pose: .reading,
                       kind: .interstitial(.almostReady)),
        OnboardingStep(id: "loader", title: "Creating {name}'s plan", pose: .phone, kind: .loader),
    ]

    /// The loader's four lines.
    static let loaderLines = [
        "Picking first lessons for {name}'s age",
        "Checking which commands {name} knows",
        "Ordering lessons for your goals",
        "Setting up your daily plan",
    ]
    /// The loader pauses after this line to ask the dog's role.
    static let roleQuestionAfter = 1
    static let roleQuestion = "What is the role of a dog in your life?"

    private static func commandOptions(group: String) -> [OnboardingOption] {
        Library.commands.filter { $0.group == group }.map { OnboardingOption(id: $0.id, title: $0.title) }
    }
}
