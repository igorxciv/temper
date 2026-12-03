/// The complete screen a Workout ends on.
public nonisolated enum Completion: Codable, Hashable, Sendable {
    /// The complete screen of a finished Intervals, Stopwatch, or timed Plan, with the record's active time.
    case total(Duration)
    /// The Rounds complete screen of Open Rounds or a custom Plan with an open Phase, once Stopped or finished.
    case rounds(RoundsSummary)
}

extension RunningDisplay {
    /// The complete screen once the Workout has ended, or `nil` while it runs and after a Stop that returns to setup.
    public nonisolated var completion: Completion? {
        switch (workout.usesOpenWorkoutPresentation, snapshot.progress) {
        case (true, .stopped(let record)), (true, .finished(let record)):
            .rounds(RoundsSummary(record: record))
        case (false, .finished(let record)):
            .total(record.activeTime)
        case (false, .stopped), (_, .running), (_, .runningOpen), (_, .paused), (_, .pausedOpen):
            nil
        }
    }
}
