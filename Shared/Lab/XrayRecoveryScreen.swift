import SwiftUI

/// X-RAY 28 — The people who make it. Not inspiration — evidence. What the recovery
/// literature actually correlates with making it out: environment, people, time,
/// and honest accounting of lapses. Four stones, no miracles.
struct XrayRecoveryScreen: View {
    struct Stone {
        let title: LocalizedStringKey
        let body: LocalizedStringKey
    }

    private let stones: [Stone] = [
        .init(title: "THE ENVIRONMENT GETS CHANGED, NOT JUST THE INTENTION",
              body: "People who block — software, self-exclusion, cash access, distance — outlast people who rely on resolve. Across studies and across decades this is the single most boring, most replicated finding in the field. It is also the entire premise of this app."),
        .init(title: "SOMEBODY KNOWS",
              body: "Recovery in isolation fails far more often than recovery witnessed by even one other human — a friend, a group, a therapist. Not because they watch you — because a secret habit is a habit with no witnesses, and the machine prefers no witnesses too."),
        .init(title: "THE BRAIN IS GIVEN MONTHS, NOT DAYS",
              body: "The reward system recalibrates slowly. Urges fade not because you argue with them but because they starve — and starving takes months. People who make it expect the long arc and don't call week three a failure of the whole project."),
        .init(title: "LAPSES ARE READ, NOT WORSHIPPED",
              body: "Almost nobody walks out in a straight line. The people who make it treat a lapse as a log entry — what triggered it, what was missing — and rebuild. The ones who don't turn one night into a verdict, and the verdict into a season."),
    ]

    @State private var openStone = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 28 · THE WAY OUT")
                    .padding(.top, 6)
                Text("The people\nwho make it.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("No miracles in this one. Just what the evidence keeps repeating about who actually gets out — four stones, in order of how boring they are.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                ForEach(Array(stones.enumerated()), id: \.offset) { i, s in
                    Button {
                        openStone = i
                    } label: {
                        HStack {
                            Text(verbatim: "0\(i + 1)")
                                .font(InkFont.mono(13, weight: .medium))
                                .foregroundStyle(openStone == i ? Ink.white : Ink.grey)
                            Spacer()
                            InkLabel(verbatim: i == openStone ? "READING" : "TAP", size: 9)
                        }
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)

                    if openStone == i {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(s.title)
                                .font(InkType.punch)
                                .foregroundStyle(Ink.white)
                                .lineSpacing(InkType.leading)
                            Text(s.body)
                                .font(InkType.body)
                                .foregroundStyle(Ink.white)
                                .lineSpacing(InkType.leading)
                                .padding(.top, 8)
                        }
                        .padding(.bottom, 8)
                    }
                    Rectangle().fill(Ink.line).frame(height: 1)
                }

                Text("NOT ONE OF THE FOUR ASKS YOU TO BECOME A DIFFERENT PERSON. THAT IS THE GOOD NEWS THE MACHINE HOPES YOU NEVER HEAR.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 16)

                Text("The threads: environment over resolve, witnesses over secrecy, time over intensity, data over shame. You will notice the first one is already true of you — you are holding it.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }
}
