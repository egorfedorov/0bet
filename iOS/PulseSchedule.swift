#if os(iOS)
import Foundation
import DeviceActivity

/// The pulse timetable: four quarter-hour windows a day, staggered so a pulse lands morning,
/// midday, evening and night. The system fires the extension at the interval start even if
/// the app never opens — that independence is the entire point of the witness design.
enum PulseSchedule {

    /// Idempotent: the flag means the loops were asked once; a failure leaves it unset
    /// and the next foreground tries again. Re-asking replaces the same-named activity,
    /// so even a repeat costs nothing.
    static func ensureRegistered() {
        let center = DeviceActivityCenter()
        for hour in [7, 13, 19, 1] {
            let name = DeviceActivityName("zerobet.pulse.\(hour)")
            let schedule = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: hour, minute: 0),
                intervalEnd: DateComponents(hour: hour, minute: 15),
                repeats: true
            )
            try? center.startMonitoring(name, during: schedule)
        }
    }
}
#endif
