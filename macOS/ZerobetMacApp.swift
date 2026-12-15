#if os(macOS)
import SwiftUI

/// The Mac build is the same instrument in another room: the day, the urge, the lab — and an
/// empty square in the menu bar that never fills. Network blocking on macOS comes through a
/// content-filter system extension in a later phase; nothing here pretends it already exists.
@main
struct ZerobetMacApp: App {
    @StateObject private var store = DayStore.shared
    @NSApplicationDelegateAdaptor(MacDelegate.self) private var delegate

    init() {
        InkFont.register()
    }

    var body: some Scene {
        WindowGroup(id: "main") {
            RootView()
                .frame(minWidth: 640, minHeight: 520)
                .environmentObject(store)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 720, height: 560)

        MenuBarExtra {
            MenuContent()
                .environmentObject(store)
        } label: {
            // The square in the menu bar is never filled. That is the whole brand, at a glance.
            Image(systemName: "square")
                .font(.system(size: 13, weight: .light))
        }
        .menuBarExtraStyle(.window)
    }
}

/// Hiding from the Dock is a Mac truth the phone cannot offer: the instrument can stand in the
/// menu bar alone, present but not advertised. The protection does not depend on being visible —
/// that is the whole point of asking for it.
final class MacDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if UserDefaults.standard.bool(forKey: "mac.hideFromDock") {
            NSApp.setActivationPolicy(.accessory)
        }
    }
}

/// What the menu bar square opens: the count, the money, one way into the urge, one into the app.
struct MenuContent: View {
    @EnvironmentObject var store: DayStore
    @Environment(\.openWindow) private var openWindow
    @AppStorage("mac.hideFromDock") private var hideFromDock = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("0bet")
                    .font(InkFont.sans(14, weight: .semibold))
                Spacer()
                InkLabel("DAY \(DayStore.padded(store.dayIndex))", color: Ink.white)
            }
            .padding(.bottom, 10)

            if store.sealed {
                InkLabel(store.isTodayPledged ? "NOTHING BET TODAY" : "THE DAY IS OPEN", color: Ink.white, size: 9)
                    .padding(.bottom, 4)

                InkLabel("MONEY KEPT · \(DayStore.money(store.moneyKept))", size: 9)
                    .padding(.bottom, 12)
            } else {
                InkLabel("NO PLEDGE SEALED YET", size: 9)
                    .padding(.bottom, 12)
            }

            InkRule()
            menuButton("OPEN THE DAY") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }

            menuButton("THE URGE IS HERE") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
                NotificationCenter.default.post(name: .init("zerobet.openUrge"), object: nil)
            }

            InkRule().padding(.top, 8)

            Button {
                hideFromDock.toggle()
                NSApp.setActivationPolicy(hideFromDock ? .accessory : .regular)
            } label: {
                HStack {
                    Text("HIDE FROM THE DOCK")
                        .font(InkFont.mono(9, weight: .medium))
                        .inkTracking(1)
                        .foregroundStyle(Ink.grey)
                    Spacer()
                    Rectangle()
                        .strokeBorder(Ink.grey, lineWidth: 1)
                        .frame(width: 10, height: 10)
                        .overlay {
                            if hideFromDock {
                                Rectangle().fill(Ink.white).padding(2)
                            }
                        }
                }
                .padding(.vertical, 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)

            InkLabel("THE SQUARE STAYS IN THE MENU BAR EITHER WAY", size: 7)
                .padding(.bottom, 4)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Text("QUIT")
                    .font(InkFont.mono(10))
                    .inkTracking(1)
                    .foregroundStyle(Ink.grey)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(width: 280)
        .background(Ink.black)
        .preferredColorScheme(.dark)
    }

    private func menuButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(InkFont.mono(10, weight: .bold))
                .inkTracking(1)
                .foregroundStyle(Ink.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 8)
    }
}
#endif
