import Testing

@testable import TemperCore

nonisolated struct WatchPreferencesTests {
    /// A workout the owner started on the Watch keeps running unless they say otherwise.
    @Test func `By default the Watch leaves another app's workout running`() {
        #expect(!WatchPreferences().takesOverOtherWorkouts)
    }

    @Test func `Taking over another app's workout reaches the Watch through the application context`() {
        let sent = WatchPreferences(takesOverOtherWorkouts: true)

        #expect(WatchPreferences(applicationContext: sent.applicationContext) == sent)
        #expect(
            WatchPreferences(applicationContext: WatchPreferences().applicationContext) == WatchPreferences())
    }

    /// Before the iPhone has sent anything, or from a build that sends something else.
    @Test func `An empty or unreadable application context gives the defaults`() {
        #expect(WatchPreferences(applicationContext: [:]) == WatchPreferences())
        #expect(WatchPreferences(applicationContext: ["takesOverOtherWorkouts": "yes"]) == WatchPreferences())
    }
}
