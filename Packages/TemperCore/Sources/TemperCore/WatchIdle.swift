/// What the Watch says outside a Workout. The Watch can't start one, so it points to the iPhone.
public nonisolated enum WatchIdle: Equatable, Sendable {
    /// Temper may run the Watch's workout session, so the iPhone opens the Watch at the next Start.
    case startOnIPhone
    /// Temper may not run the Watch's workout session. The iPhone then runs every Workout alone and never opens the
    /// Watch, so the
    /// Watch points to the only place that asks.
    case allowHeartRate
    /// The iPhone opened the Watch while another app's workout ran, and the Watch left it running.
    case otherWorkoutRunning

    /// `workoutsAllowed` is the Watch's own workout status, which is the iPhone's, because the two share one grant.
    public init(workoutsAllowed: Bool) {
        self = workoutsAllowed ? .startOnIPhone : .allowHeartRate
    }

    public var title: String {
        switch self {
        case .startOnIPhone: "Start on iPhone"
        case .allowHeartRate: "Allow Heart Rate in Temper’s Settings on iPhone"
        case .otherWorkoutRunning: "Another Workout Is Running"
        }
    }

    /// The smaller line under the title. The title already says everything when the session isn't allowed.
    public var message: String? {
        switch self {
        case .startOnIPhone: "Pick a Workout on your iPhone and tap Start."
        case .allowHeartRate: nil
        case .otherWorkoutRunning:
            "Temper left it running. To end it at Start instead, turn on Take Over Apple Watch in Settings on iPhone."
        }
    }
}
