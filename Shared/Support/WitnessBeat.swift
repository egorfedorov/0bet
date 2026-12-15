import Foundation

/// The heartbeat wire format and the poster — shared by the app and the pulse extension.
/// Deliberately dependency-free: reads flat facts from the shared container, posts once, never retries.
/// A missed beat is not an error here — silence is the signal the design is built on.
enum WitnessBeat {
    /// Two doors into the same room: the brand domain and the workers.dev origin. A domain
    /// born yesterday resolves unevenly across providers, so the beat tries the other door
    /// when the first one cannot be found — and remembers which one answered.
    static let endpoints = [
        "https://0bet.mom/beat",
        "https://zerobet-witness.egorfdrv.workers.dev/beat",
    ]
    static let group = "group.app.zerobet.shared"

    /// Facts are little primitives the app writes ahead of time — the extension never computes
    /// anything beyond the day count, so the two processes can never disagree about the math.
    static func payload(from suite: UserDefaults) -> [String: Any]? {
        guard let token = suite.string(forKey: "witness.token"), token.count >= 22,
              suite.bool(forKey: "witness.enabled") else { return nil }

        let dayZero = suite.double(forKey: "witness.dayZero")
        var day = 0
        if dayZero > 0 {
            let start = Calendar.current.startOfDay(for: Date(timeIntervalSince1970: dayZero))
            let today = Calendar.current.startOfDay(for: Date())
            day = max(1, (Calendar.current.dateComponents([.day], from: start, to: today).day ?? 0) + 1)
        }

        var body: [String: Any] = [
            "t": token,
            "day": day,
            "fc": suite.bool(forKey: "witness.fcOn"),
            "safari": suite.bool(forKey: "witness.safariOn"),
            "pledged": suite.bool(forKey: "witness.pledgedToday"),
            "armed": suite.integer(forKey: "witness.pulseArmed"),
        ]
        let label = suite.string(forKey: "witness.label") ?? ""
        if !label.isEmpty { body["label"] = label }
        let lockUntil = suite.double(forKey: "witness.lockUntil")
        if lockUntil > 0 { body["lock_until"] = lockUntil }
        let relapsedAt = suite.double(forKey: "witness.lastRelapseAt")
        if relapsedAt > 0 { body["relapsed_at"] = relapsedAt }
        return body
    }

    /// One POST, fire and forget, called from the app — asynchronous, nothing blocks.
    static func postAsync(delivered: ((Bool) -> Void)? = nil) {
        guard let suite = UserDefaults(suiteName: group), let body = payload(from: suite) else { return }
        postWithFailover(body, index: preferredIndex(in: suite)) { ok in delivered?(ok) }
    }

    /// One POST from the pulse extension — synchronous with a hard ceiling, because the system
    /// may kill the process the moment the callback returns. Ten seconds is the whole budget.
    static func postBlocking() {
        guard let suite = UserDefaults(suiteName: group), let body = payload(from: suite) else { return }
        let gate = DispatchSemaphore(value: 0)
        postWithFailover(body, index: preferredIndex(in: suite)) { _ in gate.signal() }
        _ = gate.wait(timeout: .now() + 12)
    }

    /// The last door that answered is tried first; a miss falls through to the other one.
    private static func preferredIndex(in suite: UserDefaults) -> Int {
        min(max(suite.integer(forKey: "witness.endpointIdx"), 0), endpoints.count - 1)
    }

    private static func postWithFailover(_ body: [String: Any], index: Int, done: @escaping (Bool) -> Void) {
        post(body, endpoint: endpoints[index]) { ok in
            if ok {
                UserDefaults(suiteName: group)?.set(index, forKey: "witness.endpointIdx")
                done(ok)
            } else if index + 1 < endpoints.count {
                postWithFailover(body, index: index + 1, done: done)
            } else if index > 0 {
                postWithFailover(body, index: 0, done: done)
            } else {
                done(false)
            }
        }
    }

    /// The session must outlive the task — a locally-created URLSession is deallocated
    /// the moment the function returns, and the system cancels its unfinished tasks with it.
    private static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 8
        return URLSession(configuration: c)
    }()

    private static func post(_ body: [String: Any], endpoint: String, done: @escaping (Bool) -> Void) {
        guard let data = try? JSONSerialization.data(withJSONObject: body),
              let url = URL(string: endpoint) else { return done(false) }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = data
        req.timeoutInterval = 5
        if let suite = UserDefaults(suiteName: group) {
            suite.set(Date().timeIntervalSince1970, forKey: "witness.lastBeatAttempt")
        }
        session.dataTask(with: req) { _, response, error in
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            if let suite = UserDefaults(suiteName: group) {
                suite.set("http \(code) err \(error?.localizedDescription ?? "none")", forKey: "witness.lastBeatDiag")
            }
            let ok = code == 200
            if ok, let suite = UserDefaults(suiteName: group) {
                suite.set(Date().timeIntervalSince1970, forKey: "witness.lastBeatAt")
            }
            done(ok)
        }.resume()
    }
}
