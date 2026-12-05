import Foundation

/// The bundled reads on Self Care and Today. General wellbeing information, not medical advice;
/// the last slide of every article says when to see a doctor where it matters.
enum ArticleLibrary {
    static let all: [Article] = [
        Article(
            id: "cycle-basics", title: "How does your cycle work?", topic: .period, section: "Period 101",
            pose: .calendar, tint: 0xFDE3EA, tintDark: 0x43222F,
            slides: [
                "A cycle starts on the first day of bleeding and ends the day before the next period. Anything from 21 to 35 days is common.",
                "In the first half, estrogen rises and an egg gets ready. Around the middle, the egg is released: that is ovulation.",
                "After ovulation, progesterone rises. If no pregnancy happens, both hormones drop and the lining sheds as your period.",
                "Logging a few cycles lets Petalday learn your own rhythm, so predictions get closer to you over time.",
            ],
            phases: [.follicular]
        ),
        Article(
            id: "spotting", title: "Spotting or period: what's the difference?", topic: .period, section: "Period 101",
            pose: .think, tint: 0xEDE8FB, tintDark: 0x2C2548,
            slides: [
                "Spotting is light bleeding outside your period: a few drops, often pink or brown, that don't need a pad.",
                "It can show up around ovulation, when starting or changing birth control, or early in a pregnancy.",
                "A period is a steady flow over several days that usually needs a pad, cup or tampon.",
                "Spotting that keeps coming back, or bleeding after sex, is worth a chat with your doctor.",
            ]
        ),
        Article(
            id: "why-cramps", title: "Why do period cramps happen?", topic: .period, section: "Period cramps",
            pose: .cozy, tint: 0xFDEFD9, tintDark: 0x3B2B1B,
            slides: [
                "Before and during a period, the uterus makes prostaglandins: substances that make its muscle contract.",
                "Those contractions help shed the lining, and they are what you feel as cramps in the belly, back or thighs.",
                "Heat, gentle movement and slow breathing relax the muscle. Over-the-counter pain relief taken early can help too.",
                "Cramps that stop you from daily life, or that get worse each month, deserve a check with a doctor.",
            ],
            phases: [.period, .luteal]
        ),
        Article(
            id: "cramp-tips", title: "5 small ways to ease cramps", topic: .period, section: "Period cramps",
            pose: .yoga, tint: 0xE3F2EE, tintDark: 0x1D3531,
            slides: [
                "1. Warmth: a hot-water bottle on the belly or lower back relaxes the muscle.",
                "2. Movement: a short walk or a few gentle stretches gets blood flowing.",
                "3. Water and warm drinks: they ease bloating, which can make cramps feel worse.",
                "4. Rest: sleep lowers pain sensitivity. 5. Try the cramp routine in Self Care for three calm minutes.",
            ],
            phases: [.period]
        ),
        Article(
            id: "irregular", title: "Irregular periods: what to know", topic: .period, section: "Irregular periods",
            pose: .read, tint: 0xE4EEFB, tintDark: 0x1F2C44,
            slides: [
                "A cycle is called irregular when its length changes by more than about 7 to 9 days from month to month.",
                "Stress, travel, illness, weight change, intense exercise and the first years of periods can all shift it.",
                "Petalday shows your variation in Mine, so you can see whether things are settling or changing.",
                "No period for three months, or cycles shorter than 21 days, are good reasons to talk to a doctor.",
            ]
        ),
        Article(
            id: "late-period", title: "Late period? Common reasons", topic: .period, section: "Irregular periods",
            pose: .think, tint: 0xFDE3EA, tintDark: 0x43222F,
            slides: [
                "A period a few days late is common, and most of the time it is just a longer cycle.",
                "Stress and poor sleep can delay ovulation, which pushes the whole period later.",
                "If you could be pregnant, a home test is most reliable from the day your period is due.",
                "Log the day it arrives: Petalday updates your next prediction straight away.",
            ]
        ),
        Article(
            id: "pms", title: "Getting through PMS", topic: .symptoms, section: "PMS relief",
            pose: .heart, tint: 0xEDE8FB, tintDark: 0x2C2548,
            slides: [
                "PMS is the group of changes some people feel in the week or two before a period: bloating, tender breasts, low mood.",
                "It follows the drop in hormones after ovulation, which is why it eases once bleeding starts.",
                "Regular meals, less salt and caffeine, movement and steady sleep make a real difference for many.",
                "If low mood before your period feels overwhelming, tell your doctor: it can be treated.",
            ],
            phases: [.luteal]
        ),
        Article(
            id: "bloating", title: "Feeling heavier before your period?", topic: .symptoms, section: "PMS relief",
            pose: .cozy, tint: 0xFDEFD9, tintDark: 0x3B2B1B,
            slides: [
                "Feeling a little heavier before a period is usually water, not fat. Hormones make the body hold on to fluid.",
                "It often lifts within a few days of bleeding starting.",
                "Drinking enough water, eating potassium-rich foods and easing off salty snacks can help.",
                "Weigh-ins are most useful at the same point in each cycle, so you compare like with like.",
            ],
            phases: [.luteal]
        ),
        Article(
            id: "discharge", title: "Discharge changes through your cycle", topic: .symptoms, section: "Your body",
            pose: .read, tint: 0xE3F2EE, tintDark: 0x1D3531,
            slides: [
                "Right after a period, discharge is often dry or sticky.",
                "As ovulation nears, it turns creamy, then clear and stretchy like raw egg white: your most fertile days.",
                "After ovulation it thickens again until the next period.",
                "A strong smell, itching or an unusual colour can mean an infection, so check with a doctor.",
            ],
            phases: [.fertile, .ovulation]
        ),
        Article(
            id: "ovulation", title: "Signs of ovulation", topic: .symptoms, section: "Your body",
            pose: .heart, tint: 0xFDE3EA, tintDark: 0x43222F,
            slides: [
                "Ovulation usually happens about 14 days before your next period, not always on day 14.",
                "Clear, stretchy discharge, a slight twinge on one side and a higher sex drive are common signs.",
                "Your temperature rises a little after ovulation. Logging it each morning shows the shift.",
                "Petalday marks your fertile window in orange on the calendar.",
            ],
            phases: [.fertile, .ovulation]
        ),
        Article(
            id: "sleep-cycle", title: "Why sleep changes before a period", topic: .sleep, section: "Rest well",
            pose: .sleep, tint: 0xE4EEFB, tintDark: 0x1F2C44,
            slides: [
                "In the days before a period, progesterone drops and body temperature runs a little higher, both of which can disturb sleep.",
                "A cooler room, a steady bedtime and less screen light in the last hour help the body wind down.",
                "Cramps at night ease with a warm pad and a pillow under the knees.",
                "Try the wind-down routine in Self Care before bed.",
            ],
            phases: [.luteal, .period]
        ),
        Article(
            id: "sleep-tips", title: "Can't fall asleep? Try this", topic: .sleep, section: "Rest well",
            pose: .sleep, tint: 0xEDE8FB, tintDark: 0x2C2548,
            slides: [
                "Get up at the same time every day, even after a poor night. It sets your body clock.",
                "If you're awake for more than 20 minutes, get up and do something calm in dim light until you feel sleepy.",
                "Breathe in for four, hold for four, out for six. A longer out-breath slows the heart.",
                "Keep caffeine to the morning; it stays in the body for many hours.",
            ]
        ),
    ]

    static func articles(in topic: SelfCareTopic) -> [Article] {
        topic == .discover ? all : all.filter { $0.topic == topic }
    }

    /// Reads that fit a phase first, then the rest, for the Today carousel.
    static func forPhase(_ phase: CyclePhase?, limit: Int = 3) -> [Article] {
        guard let phase else { return Array(all.prefix(limit)) }
        let matching = all.filter { $0.phases.contains(phase) }
        let rest = all.filter { !$0.phases.contains(phase) }
        return Array((matching + rest).prefix(limit))
    }
}
