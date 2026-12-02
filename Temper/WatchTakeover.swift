import Foundation
import Observation
import TemperCore
import WatchConnectivity

/// The owner's Settings switch for letting Temper take Apple Watch over at Start, even when that ends Apple Workout or
/// another app's workout. It's off until they turn it on, so a workout they started keeps running, and Temper then
/// runs on the iPhone alone.
///
/// The Watch decides before it hears from the iPhone, so the switch goes to it ahead of time, as `WatchPreferences` in
/// WatchConnectivity's application context. It's sent on each change and whenever the Watch's state changes, such as
/// once Temper is installed on it.
@Observable
final class WatchTakeover: NSObject {
    /// Where ``isOn`` is kept.
    static let isOnKey = "takesOverOtherWorkouts"

    var isOn: Bool {
        didSet {
            defaults.set(isOn, forKey: Self.isOnKey)
            send()
        }
    }

    /// Whether an Apple Watch is paired, so Settings offers the switch only to someone with one.
    private(set) var hasWatch = false

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let session: WCSession?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isOn = defaults.object(forKey: Self.isOnKey) as? Bool ?? false
        session = WCSession.isSupported() ? .default : nil
        super.init()
        session?.delegate = self
        session?.activate()
    }

    /// A send that fails, as with no Watch app to send to, is made again on the Watch's next change of state.
    private func send() {
        guard let session, session.activationState == .activated, session.isPaired, session.isWatchAppInstalled
        else { return }
        try? session.updateApplicationContext(WatchPreferences(takesOverOtherWorkouts: isOn).applicationContext)
    }

    private func watchChanged() {
        hasWatch = session?.isPaired ?? false
        send()
    }
}

extension WatchTakeover: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        Task { @MainActor in self.watchChanged() }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in self.watchChanged() }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    /// The owner switched to another Watch, which needs a session of its own.
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
