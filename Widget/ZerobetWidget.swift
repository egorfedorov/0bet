import WidgetKit
import SwiftUI

/// The square on the home screen and the lock screen. Duolingo taught the industry that the
/// widget is the strongest habit surface there is — so this one carries the same two facts
/// Duolingo's does and nothing more: how long the run is, and whether today is spoken for.
/// What it never does is beg: no guilt faces, no escalation, no countdown pressure art.
/// The instrument reports. The calm is the pressure.
struct WidgetSnapshot {
    var dayIndex = 1
    var moneyKept = 0.0
    var pledgedToday = false
    var sealed = false
    var secondsLeft = 0

    static func read() -> WidgetSnapshot {
        var s = WidgetSnapshot()
        guard let suite = UserDefaults(suiteName: "group.app.zerobet.shared"),
              let dict = suite.dictionary(forKey: "widget.snapshot") else { return s }
        s.dayIndex = dict["dayIndex"] as? Int ?? 1
        s.moneyKept = dict["moneyKept"] as? Double ?? 0
        s.pledgedToday = dict["pledgedToday"] as? Bool ?? false
        s.sealed = dict["sealed"] as? Bool ?? false
        s.secondsLeft = dict["secondsLeft"] as? Int ?? 0
        return s
    }

    var moneyShort: String {
        let whole = Int(moneyKept)
        var digits = String(whole)
        var tail = ""
        while digits.count > 3 {
            tail = "," + digits.suffix(3) + tail
            digits = String(digits.dropLast(3))
        }
        return "$" + digits + tail
    }
}

struct DayEntry: TimelineEntry {
    let date: Date
    let snap: WidgetSnapshot
}

struct DayProvider: TimelineProvider {
    func placeholder(in context: Context) -> DayEntry {
        DayEntry(date: .now, snap: WidgetSnapshot())
    }

    func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
        completion(DayEntry(date: .now, snap: WidgetSnapshot.read()))
    }

    /// Fifteen-minute steps for the next three hours — the square does not need the second hand,
    /// and the day count only turns at midnight.
    func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
        let now = Date()
        var entries: [DayEntry] = []
        for step in 0..<12 {
            let date = now.addingTimeInterval(TimeInterval(step * 15 * 60))
            entries.append(DayEntry(date: date, snap: WidgetSnapshot.read()))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

@main
struct ZerobetWidgetBundle: WidgetBundle {
    init() {
        InkFont.register()
    }

    var body: some Widget {
        DayWidget()
    }
}

struct DayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "zerobet.day", provider: DayProvider()) { entry in
            DayWidgetView(entry: entry)
        }
        .configurationDisplayName(String(localized: "The empty square"))
        .description(String(localized: "The day count and what the machine did not get. One tap on the urge line opens help before the casino can open."))
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}

struct DayWidgetView: View {
    @Environment(\.widgetFamily) var family
    var entry: DayEntry

    var body: some View {
        switch family {
        case .accessoryCircular: circular
        case .accessoryRectangular: rectangular
        case .accessoryInline: inline
        case .systemMedium: medium
        default: small
        }
    }

    // MARK: lock screen

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            Rectangle()
                .strokeBorder(.white, lineWidth: 1.5)
                .padding(9)
            Text("\(entry.snap.dayIndex)")
                .font(InkFont.mono(16, weight: .bold))
        }
        .widgetURL(URL(string: "zerobet://day"))
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("DAY \(entry.snap.dayIndex) — \(entry.snap.pledgedToday ? "NOTHING BET" : "THE DAY IS OPEN")")
                .font(InkFont.mono(10, weight: .bold))
            Text("\(entry.snap.moneyShort) KEPT")
                .font(InkFont.mono(10, weight: .medium))
        }
        .widgetURL(URL(string: "zerobet://day"))
    }

    private var inline: some View {
        Text("DAY \(entry.snap.dayIndex) · \(entry.snap.moneyShort) KEPT")
            .widgetURL(URL(string: "zerobet://day"))
    }

    // MARK: home screen

    private var small: some View {
        VStack(spacing: 0) {
            Rectangle()
                .strokeBorder(Color.white.opacity(entry.snap.pledgedToday ? 1 : 0.35), lineWidth: 2)
                .frame(width: 44, height: 44)
            Text("DAY \(String(format: "%d", entry.snap.dayIndex))")
                .font(InkFont.mono(11, weight: .bold))
                .inkTracking(1.5)
                .foregroundStyle(.white)
                .padding(.top, 12)
            Text("\(entry.snap.moneyShort) KEPT")
                .font(InkFont.mono(8, weight: .medium))
                .inkTracking(1)
                .foregroundStyle(Color(white: 0.55))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .widgetURL(URL(string: "zerobet://day"))
    }

    private var medium: some View {
        HStack(spacing: 0) {
            Link(destination: URL(string: "zerobet://day")!) {
                VStack(spacing: 0) {
                    Rectangle()
                        .strokeBorder(Color.white.opacity(entry.snap.pledgedToday ? 1 : 0.35), lineWidth: 2)
                        .frame(width: 52, height: 52)
                    Text("DAY \(String(format: "%d", entry.snap.dayIndex))")
                        .font(InkFont.mono(12, weight: .bold))
                        .inkTracking(1.5)
                        .foregroundStyle(.white)
                        .padding(.top, 10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            Rectangle().fill(Color(white: 0.23)).frame(width: 1).padding(.vertical, 8)
            VStack(alignment: .leading, spacing: 0) {
                row("MONEY KEPT", entry.snap.moneyShort)
                row("TODAY", entry.snap.pledgedToday ? "SPOKEN FOR" : "STILL OPEN")
                Spacer(minLength: 0)
                Link(destination: URL(string: "zerobet://urge")!) {
                    Text("THE URGE →")
                        .font(InkFont.mono(9, weight: .bold))
                        .inkTracking(1.2)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(Color.white)
                }
            }
            .padding(.leading, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, 2)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }

    private func row(_ key: String, _ value: String) -> some View {
        HStack {
            Text(key)
                .font(InkFont.mono(8, weight: .medium))
                .inkTracking(1)
                .foregroundStyle(Color(white: 0.55))
            Spacer()
            Text(value)
                .font(InkFont.mono(8, weight: .bold))
                .inkTracking(1)
                .foregroundStyle(.white)
        }
        .padding(.vertical, 3)
    }
}
