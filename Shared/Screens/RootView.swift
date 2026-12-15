import SwiftUI

/// The root: the launch plays once, the pledge is asked once, and then the app is three rooms
/// and a rail — the lab, the day, help. On the phone the urge and the lock are sheets over the
/// day; on the Mac they are pages of the same window, because a Mac app is not a tall phone.
struct RootView: View {
    @ObservedObject private var store = DayStore.shared
    var shieldHookup: (() -> Void)? = nil

    @State private var launched = false
    @State private var scene: InkRail.Destination = .day
    @State private var urgeUp = false
    @State private var lockUp = false
    /// Mac-only: when a sheet would be a page, it is this page.
    @State private var macOverlay: MacOverlay? = nil

    enum MacOverlay {
        case urge, lock
    }

    private var debugShareCard: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-debug-sharecard")
        #else
        false
        #endif
    }

    init(shieldHookup: (() -> Void)? = nil) {
        self.shieldHookup = shieldHookup
        if DebugSeed.scene == "lab" { _scene = State(initialValue: .lab) }
        if DebugSeed.scene == "help" { _scene = State(initialValue: .help) }
        #if os(macOS)
        if DebugSeed.sheet == "urge" { _macOverlay = State(initialValue: .urge) }
        if DebugSeed.sheet == "lock" { _macOverlay = State(initialValue: .lock) }
        #else
        if DebugSeed.sheet == "urge" { _urgeUp = State(initialValue: true) }
        if DebugSeed.sheet == "lock" { _lockUp = State(initialValue: true) }
        #endif
        if DebugSeed.scene != nil || ProcessInfo.processInfo.arguments.contains("-debug-sealed") {
            _launched = State(initialValue: true)
        }
    }

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()

            if debugShareCard {
                ShareCardView(days: 12, moneyKept: "$450.77", spinsNotMade: "4,507")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !launched {
                LaunchOverlay(done: $launched)
            } else if !store.sealed {
                OnboardingScreen(onSealed: {
                    withAnimation(.inkMove) { scene = .day }
                }, shieldHookup: shieldHookup)
            } else {
                main
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            DebugSeed.apply(to: DayStore.shared)
            DebugSeed.applyWitness()
            DebugSeed.applyProbe()
        }
        .onOpenURL { url in
            guard url.scheme == "zerobet" else { return }
            withAnimation(.inkMove) {
                scene = .day
                if url.host == "urge" { openUrge() }
            }
        }
        #if os(macOS)
        .onReceive(NotificationCenter.default.publisher(for: .init("zerobet.openUrge"))) { _ in
            guard store.sealed else { return }
            withAnimation(.inkMove) {
                scene = .day
                openUrge()
            }
        }
        #endif
    }

    private func openUrge() {
        #if os(macOS)
        macOverlay = .urge
        #else
        urgeUp = true
        #endif
    }

    private func openLock() {
        #if os(macOS)
        macOverlay = .lock
        #else
        lockUp = true
        #endif
    }

    // MARK: - the two shells

    private var main: some View {
        #if os(macOS)
        macShell
        #else
        iosShell
        #endif
    }

    #if os(macOS)
    /// The Mac shell: an instrument rack, not a phone. A narrow rail of destinations on the
    /// left, the room on the right, and what would be a modal on the phone becomes the room.
    private var macShell: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("0bet")
                    .font(InkFont.sans(15, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .padding(.bottom, 26)
                macRailItem("DAY", .day, square: true)
                macRailItem("LAB", .lab)
                macRailItem("HELP", .help)
                Spacer()
                InkLabel("DAY \(DayStore.padded(store.dayIndex))", size: 8)
                    .padding(.bottom, 4)
                if store.isTodayPledged {
                    InkLabel("SPOKEN FOR", size: 8)
                } else {
                    InkLabel("STILL OPEN", size: 8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
            .frame(width: 108)
            .overlay(alignment: .trailing) {
                Rectangle().fill(Ink.line).frame(width: Ink.hairline)
            }

            ZStack {
                if let overlay = macOverlay {
                    Group {
                        switch overlay {
                        case .urge: UrgeScreen { withAnimation(.inkMove) { macOverlay = nil } }
                        case .lock: CommitmentScreen { withAnimation(.inkMove) { macOverlay = nil } }
                        }
                    }
                    .frame(maxWidth: 460)
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
                } else {
                    Group {
                        switch scene {
                        case .day: DayScreen(onUrge: openUrge, onCommitment: openLock)
                        case .lab: LabScreen()
                        case .help: HelpScreen()
                        }
                    }
                    .frame(maxWidth: 460)
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func macRailItem(_ title: LocalizedStringKey, _ dest: InkRail.Destination, square: Bool = false) -> some View {
        Button {
            withAnimation(.inkMove) {
                macOverlay = nil
                scene = dest
            }
        } label: {
            HStack(spacing: 8) {
                if square {
                    Rectangle()
                        .strokeBorder(scene == dest && macOverlay == nil ? Ink.white : Ink.grey, lineWidth: 1.5)
                        .frame(width: 11, height: 11)
                }
                Text(title)
                    .font(InkFont.mono(10, weight: .medium))
                    .inkTracking(1.2)
                    .foregroundStyle(scene == dest && macOverlay == nil ? Ink.white : Ink.grey)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    #endif

    #if os(iOS)
    private var iosShell: some View {
        VStack(spacing: 0) {
            Group {
                switch scene {
                case .day:
                    DayScreen(onUrge: openUrge, onCommitment: openLock)
                case .lab:
                    LabScreen()
                case .help:
                    HelpScreen()
                }
            }
            .frame(maxHeight: .infinity)

            InkRail(current: scene) { dest in
                withAnimation(.inkMove) { scene = dest }
            }
        }
        .sheet(isPresented: $urgeUp) {
            ZStack {
                Ink.black.ignoresSafeArea()
                UrgeScreen { urgeUp = false }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $lockUp) {
            ZStack {
                Ink.black.ignoresSafeArea()
                CommitmentScreen { lockUp = false }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
    }
    #endif
}
