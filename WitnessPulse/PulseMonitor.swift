import DeviceActivity
import Foundation

/// The pulse keeper. The system wakes this extension at the edges of the schedules the app
/// registered — even when the app itself is long dead — and the beat goes out from here.
/// Six megabytes of memory and no debugger: the whole extension is one POST and nothing else.
/// If the app is deleted or the authorization is revoked, the beats simply stop,
/// and the silence on the witness page is itself the message.
class PulseMonitor: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        WitnessBeat.postBlocking()
    }

    /// The far edge of the window is a second chance for the same beat — if the start
    /// found the phone asleep or offline, the end often does not. Two beats per window,
    /// four windows a day: eight daily proofs of life, and silence stays loud.
    override func intervalDidEnd(for activity: DeviceActivityName) {
        WitnessBeat.postBlocking()
    }
}
