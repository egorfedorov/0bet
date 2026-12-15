import SwiftUI

/// X-RAY 16 — The mirror business. Regulators block casino domains; the casino answers
/// with mirrors — copies on fresh domains, deployed in an hour for the price of lunch.
/// Here you play the regulator: block the domain, watch what comes back. The asymmetry
/// is the x-ray — and the reason this app blocks on your device instead of waiting
/// for anyone's list.
struct XrayMirrorsScreen: View {
    @State private var blocked = 0
    @State private var alive: [Int] = [1]
    @State private var nextId = 2
    @State private var totalSpawned = 1
    @State private var done = false

    private func blockOne() {
        guard !alive.isEmpty else { return }
        alive.removeFirst()
        blocked += 1
        // each block spawns two fresh mirrors
        alive.append(nextId); nextId += 1
        alive.append(nextId); nextId += 1
        totalSpawned += 2
        if blocked >= 8 { done = true }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 16 · THE INDUSTRY")
                    .padding(.top, 6)
                Text("The mirror\nbusiness.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("You are the regulator now. There is one illegal casino domain. Block it — the button works instantly, which is already kinder than reality: a real block takes weeks of procedure. Watch what answers.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if !done { gameBody } else { doneBody }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var gameBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(blocked)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("YOU BLOCKED", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(alive.count)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("LIVE RIGHT NOW", size: 9.5)
                }
            }
            .padding(.top, 18)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(alive.prefix(12), id: \.self) { id in
                    Text(verbatim: "casino-\(id).com")
                        .font(InkFont.mono(11))
                        .foregroundStyle(Ink.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .overlay(Rectangle().stroke(Ink.line, lineWidth: 1))
                }
            }
            .padding(.top, 14)

            InkButton(title: "BLOCK THE OLDEST ONE", style: .primary, height: 52) { blockOne() }
                .padding(.top, 14)

            Text("A mirror costs the casino a $10 domain and one hour. Your block costs the state weeks. Keep blocking — the arithmetic is the x-ray.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 12)
                .padding(.bottom, 24)
        }
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(blocked)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("BLOCKED BY YOU", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(totalSpawned)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("SPAWNED IN ANSWER", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("Every block birthed two mirrors. You never fell behind because you were slow — you fell behind because the costs are asymmetric by design: blocking is law, mirroring is lunch money.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("This is why this app does not wait for anyone's list. The one perimeter you fully control is your own device — the wall goes up there, in minutes, and the mirror business can spawn a thousand domains without ever reaching you.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("THE REGULATOR FIGHTS THE MACHINE ON ITS HOME FIELD — THE INTERNET. THE SHIELD FIGHTS IT ON YOURS: THE LAST CENTIMETER BEFORE YOUR EYES.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Domain blocking is real policy in dozens of countries, and real operators treat it as a line item: mirror rotation is budgeted, documented and continuous. None of this is secret — it is simply cheaper to comply with than to stop.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "BLOCK THEM AGAIN", style: .outline, height: 48) {
                blocked = 0; alive = [1]; nextId = 2; totalSpawned = 1; done = false
            }
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
    }
}
