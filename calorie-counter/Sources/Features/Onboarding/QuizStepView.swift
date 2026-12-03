import SwiftUI

/// Picks the view for a step's kind.
struct QuizStepView: View {
    let context: QuizContext

    var body: some View {
        switch context.step.kind {
        case .welcome: WelcomeStep(context: context)
        case .carousel: CarouselStep(context: context)
        case .name: NameStep(context: context)
        case let .choice(question): ChoiceStep(context: context, question: question)
        case .body: BodyStep(context: context)
        case .target: TargetStep(context: context)
        case .dietChart: DietChartStep(context: context)
        case .eventDate: EventDateStep(context: context)
        case .consent: ConsentStep(context: context)
        case .account: AccountStep(context: context)
        case .loader: LoaderStep(context: context)
        case .quote: QuoteStep(context: context)
        case let .prediction(update): PredictionStep(context: context, update: update)
        case let .info(info): InfoStep(context: context, info: info)
        case .invite: InviteStep(context: context)
        case .science: ScienceStep(context: context)
        case .program: ProgramStep(context: context)
        case .guarantee: GuaranteeStep(context: context)
        }
    }
}
