import Foundation

/// Short reads that come with the app. General information, not medical advice;
/// the last slide of every article says when to see a doctor where it matters.
enum ArticleLibrary {
    static let all: [Article] = [
        Article(
            id: "cycle-basics", title: "How does your cycle work?", section: "Period 101", art: .flower,
            slides: [
                "A cycle starts on the first day of bleeding and ends the day before the next period. Anything from 21 to 35 days is common.",
                "In the first half, estrogen rises and an egg gets ready. Around the middle, the egg is released: that is ovulation.",
                "After ovulation, progesterone rises. If no pregnancy happens, both hormones drop and the lining sheds as your period.",
                "Logging a few cycles lets Petalday learn your own rhythm, so the likely dates get closer to yours over time.",
            ],
            phases: [.before]
        ),
        Article(
            id: "spotting", title: "Spotting or period: what's the difference?", section: "Period 101", art: .flower, isForAdults: true,
            slides: [
                "Spotting is light bleeding outside your period: a few drops, often pink or brown, that don't need a pad.",
                "It can show up around ovulation, when starting or changing birth control, or early in a pregnancy.",
                "A period is a steady flow over several days that usually needs a pad, cup or tampon.",
                "Spotting that keeps coming back, or bleeding after sex, is worth a chat with your doctor.",
            ]
        ),
        Article(
            id: "why-cramps", title: "Why do period cramps happen?", section: "Period cramps", art: .posy(.cozy),
            slides: [
                "Before and during a period, the uterus makes prostaglandins: substances that make its muscle contract.",
                "Those contractions help shed the lining, and they are what you feel as cramps in the belly, back or thighs.",
                "Heat, gentle movement and slow breathing relax the muscle. Over-the-counter pain relief taken early can help too.",
                "Cramps that stop you from daily life, or that get worse each month, deserve a check with a doctor.",
            ],
            phases: [.period, .after]
        ),
        Article(
            id: "cramp-tips", title: "5 small ways to ease cramps", section: "Period cramps", art: .posy(.knees),
            slides: [
                "1. Warmth: a hot-water bottle on the belly or lower back relaxes the muscle.",
                "2. Movement: a short walk or a few gentle stretches gets blood flowing.",
                "3. Water and warm drinks: they ease bloating, which can make cramps feel worse.",
                "4. Rest: sleep lowers pain sensitivity. 5. Try the cramp routine in Care for three calm minutes.",
            ],
            phases: [.period]
        ),
        Article(
            id: "irregular", title: "Irregular periods: what to know", section: "Irregular periods", art: .posy(.side),
            slides: [
                "A cycle is called irregular when its length changes by more than about 7 to 9 days from month to month.",
                "Stress, travel, illness, weight change, intense exercise and the first years of periods can all shift it.",
                "Your herbarium shows how far your cycles are apart, so you can see whether things are settling or changing.",
                "No period for three months, or cycles shorter than 21 days, are good reasons to talk to a doctor.",
            ]
        ),
        Article(
            id: "late-period", title: "Late period? Common reasons", section: "Irregular periods", art: .posy(.cozy), isForAdults: true,
            slides: [
                "A period a few days late is common, and most of the time it is just a longer cycle.",
                "Stress and poor sleep can delay ovulation, which pushes the whole period later.",
                "If you could be pregnant, a home test is most reliable from the day your period is due.",
                "Log the day it arrives: the next likely date changes at once.",
            ]
        ),
        Article(
            id: "pms", title: "Getting through PMS", section: "PMS relief", art: .posy(.child),
            slides: [
                "PMS is the group of changes some people feel in the week or two before a period: bloating, tender breasts, low mood.",
                "It follows the drop in hormones after ovulation, which is why it eases once bleeding starts.",
                "Regular meals, less salt and caffeine, movement and steady sleep make a real difference for many.",
                "If low mood before your period feels overwhelming, tell your doctor: it can be treated.",
            ],
            phases: [.after]
        ),
        Article(
            id: "bloating", title: "Feeling heavier before your period?", section: "PMS relief", art: .posy(.twist),
            slides: [
                "Feeling a little heavier before a period is usually water, not fat. Hormones make the body hold on to fluid.",
                "It often lifts within a few days of bleeding starting.",
                "Drinking enough water, eating potassium-rich foods and easing off salty snacks can help.",
                "Weigh-ins are most useful at the same point in each cycle, so you compare like with like.",
            ],
            phases: [.after]
        ),
        Article(
            id: "discharge", title: "Discharge changes through your cycle", section: "Your body", art: .flower, isForAdults: true,
            slides: [
                "Right after a period, discharge is often dry or sticky.",
                "As ovulation nears, it turns creamy, then clear and stretchy like raw egg white: your most fertile days.",
                "After ovulation it thickens again until the next period.",
                "A strong smell, itching or an unusual colour can mean an infection, so check with a doctor.",
            ],
            phases: [.fertile, .bloom]
        ),
        Article(
            id: "ovulation", title: "Signs of ovulation", section: "Your body", art: .flower, isForAdults: true,
            slides: [
                "Ovulation usually happens about 14 days before your next period, not always on day 14.",
                "Clear, stretchy discharge, a slight twinge on one side and a higher sex drive are common signs.",
                "Your temperature rises a little after ovulation. Logging it each morning shows the shift.",
                "On your flower, the likely fertile days are the gold petals. They are an estimate and no birth control.",
            ],
            phases: [.fertile, .bloom]
        ),
        Article(
            id: "sleep-cycle", title: "Why sleep changes before a period", section: "Rest well", art: .posy(.sleep),
            slides: [
                "In the days before a period, progesterone drops and body temperature runs a little higher, both of which can disturb sleep.",
                "A cooler room, a steady bedtime and less screen light in the last hour help the body wind down.",
                "Cramps at night ease with a warm pad and a pillow under the knees.",
                "Try the wind-down routine in Care before bed.",
            ],
            phases: [.after, .period]
        ),
        Article(
            id: "sleep-tips", title: "Can't fall asleep? Try this", section: "Rest well", art: .posy(.legs),
            slides: [
                "Get up at the same time every day, even after a poor night. It sets your body clock.",
                "If you're awake for more than 20 minutes, get up and do something calm in dim light until you feel sleepy.",
                "Breathe in for four, hold for four, out for six. A longer out-breath slows the heart.",
                "Keep caffeine to the morning; it stays in the body for many hours.",
            ]
        ),
    ]

    /// Reads for these days first, then the rest.
    static func sorted(for phase: CycleBook.Phase?, isChild: Bool, hidesFertile: Bool) -> [Article] {
        let open = all.filter { !(isChild && $0.isForAdults) && !(hidesFertile && $0.id == "ovulation") }
        guard let phase else { return open }
        return open.filter { $0.phases.contains(phase) } + open.filter { !$0.phases.contains(phase) }
    }
}
