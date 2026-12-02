import Foundation
import TemperCore
import WatchConnectivity

/// What the iPhone's Settings last told the Watch, through WatchConnectivity's application context. It's also kept in
/// the Watch's own defaults, for a launch where the session doesn't activate in time.
final class WatchPreferencesStore: NSObject {
    static let shared = WatchPreferencesStore()

    /// Where the last application context is kept.
    nonisolated private static let contextKey = "watchPreferences"

    private let defaults = UserDefaults.standard

    /// Called as the app launches, so the session is likely active by the time the iPhone opens it for a Workout.
    func activate() {
        guard WCSession.isSupported(), WCSession.default.activationState == .notActivated else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// The latest preferences. A session that hasn't activated is given up to 2 s, well inside the iPhone's 10 s window,
    /// before the kept ones are used.
    func current() async -> WatchPreferences {
        activate()
        let session = WCSession.default
        for _ in 0..<20 where session.activationState != .activated {
            try? await Task.sleep(for: .milliseconds(100))
        }
        if session.activationState == .activated, !session.receivedApplicationContext.isEmpty {
            keep(session.receivedApplicationContext)
        }
        return WatchPreferences(applicationContext: defaults.dictionary(forKey: Self.contextKey) ?? [:])
    }

    private func keep(_ context: [String: Any]) {
        defaults.set(context, forKey: Self.contextKey)
    }
}

extension WatchPreferencesStore: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {}

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        // UserDefaults is safe from any thread, so the context is kept here rather than sent across actors.
        UserDefaults.standard.set(applicationContext, forKey: Self.contextKey)
    }
}
