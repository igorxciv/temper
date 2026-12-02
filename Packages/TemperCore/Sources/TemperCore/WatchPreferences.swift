/// What the iPhone's Settings tell the Watch ahead of a Workout.
///
/// The Watch decides whether to start its session before it hears from the iPhone, when all it has is the workout
/// configuration, which carries nothing of Temper's. So these go ahead of time, in WatchConnectivity's application
/// context, which the system keeps and hands the Watch app when it runs.
public nonisolated struct WatchPreferences: Equatable, Sendable {
    /// Whether the Watch starts its session even while another app's workout runs, such as Apple Workout, which ends
    /// that workout. Off, the Watch leaves it running and follows nothing. See ``OtherWorkout``.
    public var takesOverOtherWorkouts: Bool

    public init(takesOverOtherWorkouts: Bool = false) {
        self.takesOverOtherWorkouts = takesOverOtherWorkouts
    }

    private static var takesOverOtherWorkoutsKey: String { "takesOverOtherWorkouts" }

    /// The preferences as an application context, which takes only property-list values.
    public var applicationContext: [String: Any] {
        [Self.takesOverOtherWorkoutsKey: takesOverOtherWorkouts]
    }

    /// Reads an application context. A missing or unreadable value, as before the iPhone has sent any, is the default.
    public init(applicationContext: [String: Any]) {
        takesOverOtherWorkouts = applicationContext[Self.takesOverOtherWorkoutsKey] as? Bool ?? false
    }
}
