import SwiftUI
#if os(iOS)
import UIKit
#else
import AppKit
#endif
import CoreImage.CIFilterBuiltins

/// The witness. One chosen person, one link, no accounts: the page shows the clean day,
/// the shields and the pulse — and if the protection dies, the silence becomes the message.
/// This is the first thing in the product that leaves the device at all, so the screen
/// prints exactly what leaves and what never does. The honesty is not decoration.
struct WitnessScreen: View {
    @ObservedObject private var witness = WitnessStore.shared
    var onClose: () -> Void

    #if os(iOS)
    @State private var shareUp = false
    #endif
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    InkLabel("THE WITNESS")
                    Spacer()
                    Button(action: onClose) {
                        Text("DONE")
                            .font(InkFont.mono(11, weight: .bold))
                            .inkTracking(1)
                            .foregroundStyle(Ink.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Ink.white)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 6)

                SlashedCherryMark(size: 46)
                    .padding(.top, 16)

                Text("Mom will know.")
                    .font(InkFont.sans(28, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .padding(.top, 14)

                Text("Choose one person you trust. They get one link — no app, no account — and see a live page: your clean day, your shields, your last pulse.\n\nIf the protection dies, the pulse falls silent. Silence is the message. That is the moment they promised to care about.")
                    .font(InkFont.sans(16))
                    .lineSpacing(5)
                    .foregroundStyle(Ink.white)
                    .padding(.top, 14)

                if witness.isSetUp {
                    activeBlock
                } else {
                    setupBlock
                }

                honestyNote
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 40)
        }
        .background(Ink.black.ignoresSafeArea())
        #if os(iOS)
        .sheet(isPresented: $shareUp) {
            if let url = witness.linkURL {
                WitnessShareSheet(items: [shareText(url)])
            }
        }
        #endif
    }

    // MARK: not set up yet

    private var setupBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkButton(title: "CREATE THE WITNESS LINK", height: 46) {
                witness.createChannel()
                witness.beatNow()
            }
            .padding(.top, 24)
            InkLabel("THE LINK IS THE ONLY KEY. WHOEVER HOLDS IT SEES THE PAGE — SHARE IT WITH EXACTLY ONE PERSON.", size: 11)
                .lineSpacing(3)
                .padding(.top, 10)
        }
    }

    // MARK: the live channel

    private var activeBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let url = witness.linkURL {
                qrBlock(url.absoluteString)
                    .padding(.top, 24)

                Button {
                    copyLink(url.absoluteString)
                } label: {
                    HStack {
                        Text(verbatim: "0bet.mom/w/\(witness.token.prefix(10))…")
                            .font(InkFont.mono(13, weight: .medium))
                            .foregroundStyle(Ink.white)
                        Spacer()
                        Text(copied ? "COPIED" : "COPY")
                            .font(InkFont.mono(11, weight: .bold))
                            .inkTracking(1)
                            .foregroundStyle(copied ? Ink.grey : Ink.white)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 14)
                    .overlay(Rectangle().stroke(Ink.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(.top, 14)

                InkButton(title: "SEND THE LINK", height: 46) {
                    #if os(iOS)
                    shareUp = true
                    #else
                    copyLink(shareText(url))
                    copied = true
                    #endif
                }
                .padding(.top, 12)

                statusRows

                if witness.enabled {
                    InkButton(title: "NEW LINK — THE OLD ONE DIES", style: .outline, height: 44) {
                        witness.resetChannel()
                        witness.beatNow()
                    }
                    .padding(.top, 18)
                    InkLabel("FOR WHEN THE PAGE ENDED UP WITH THE WRONG PERSON. THE OLD LINK TURNS INTO NOTHING, INSTANTLY.", size: 11)
                        .lineSpacing(3)
                        .padding(.top, 8)
                }

                Toggle(isOn: Binding(
                    get: { witness.enabled },
                    set: { witness.setEnabled($0) }
                )) {
                    Text(witness.enabled ? "The pulse is on" : "The pulse is paused")
                        .font(InkFont.sans(16))
                        .foregroundStyle(Ink.white)
                }
                .tint(Ink.white)
                .padding(.top, 20)
            }
        }
    }

    private var statusRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkRule().padding(.top, 20)
            HStack {
                InkLabel("LAST PULSE SENT", size: 11)
                Spacer()
                InkLabel(verbatim: lastBeatText, color: Ink.white, size: 11)
            }
            .padding(.vertical, 9)
            .overlay(alignment: .bottom) { InkRule() }
            HStack {
                InkLabel("PULSE WHEN CLOSED", size: 11)
                Spacer()
                InkLabel(witness.pulseArmed >= 4 ? "armed" : "not armed",
                         color: witness.pulseArmed >= 4 ? Ink.grey : Ink.white, size: 11)
            }
            .padding(.vertical, 9)
            .overlay(alignment: .bottom) { InkRule() }
        }
        .onAppear { witness.refreshPulseState() }
    }

    private var lastBeatText: String {
        guard witness.lastBeatAt > 0 else { return String(localized: "never yet") }
        let mins = Int((Date().timeIntervalSince1970 - witness.lastBeatAt) / 60)
        if mins < 1 { return String(localized: "just now") }
        if mins < 90 { return String(localized: "\(mins) min ago") }
        return String(localized: "\(mins / 60) h ago")
    }

    // MARK: the honesty block — what leaves the device

    private var honestyNote: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkRule().padding(.top, 26)
            InkLabel("WHAT LEAVES THE DEVICE", size: 11)
                .padding(.top, 12)
            Text("The day count, the state of the shields, the time of the last pulse. Nothing else. Never your name, never the list of your apps, never anything you type here. The server keeps one row per link and forgets nothing because there is nothing to forget.")
                .font(InkFont.sans(15))
                .lineSpacing(5)
                .foregroundStyle(Ink.grey)
                .padding(.top, 8)
        }
    }

    // MARK: the qr — black on white, because scanners are honest machines

    private func qrBlock(_ content: String) -> some View {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(content.utf8)
        filter.correctionLevel = "M"
        let scale: CGFloat = 10
        let uiImage: Image? = {
            guard let ci = filter.outputImage else { return nil }
            let scaled = ci.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
            let ctx = CIContext()
            guard let cg = ctx.createCGImage(scaled, from: scaled.extent) else { return nil }
            #if os(iOS)
            return Image(uiImage: UIImage(cgImage: cg))
            #else
            return Image(nsImage: NSImage(cgImage: cg, size: NSSize(width: scaled.extent.width, height: scaled.extent.height)))
            #endif
        }()
        return HStack {
            Spacer()
            if let uiImage {
                uiImage
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 168, height: 168)
                    .padding(14)
                    .background(Color.white)
            }
            Spacer()
        }
    }

    private func shareText(_ url: URL) -> String {
        String(localized: "Be my witness — this page shows whether my protection is still alive: ") + url.absoluteString
    }

    private func copyLink(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #else
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
        copied = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copied = false }
    }
}

#if os(iOS)
/// The system share sheet, minimal as it should be.
struct WitnessShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif
