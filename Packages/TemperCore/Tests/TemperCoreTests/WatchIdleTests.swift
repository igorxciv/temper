import Testing

@testable import TemperCore

struct WatchIdleTests {
    @Test func `With workouts allowed, the idle Watch sends the owner to Start on the iPhone`() {
        let idle = WatchIdle(workoutsAllowed: true)

        #expect(idle.title == "Start on iPhone")
        #expect(idle.message == "Pick a Workout on your iPhone and tap Start.")
    }

    /// Without workout permission the iPhone never opens the Watch at Start, so "Start on iPhone" would mislead.
    @Test func `Without workouts allowed, the idle Watch sends the owner to Temper's Settings on the iPhone`() {
        let idle = WatchIdle(workoutsAllowed: false)

        #expect(idle.title == "Allow Heart Rate in Temper’s Settings on iPhone")
        #expect(idle.message == nil)
    }

    @Test func `Left beside another app's workout, the Watch says it left it running and points to the iPhone`() {
        let idle = WatchIdle.otherWorkoutRunning

        #expect(idle.title == "Another Workout Is Running")
        #expect(
            idle.message
                == "Temper left it running. To end it at Start instead, turn on Take Over Apple Watch in Settings on "
                + "iPhone.")
    }
}
