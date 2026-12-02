---
status: accepted
---

# The Watch leaves another app's workout running

Apple Watch runs one workout session at a time, across all apps, and the one that starts second ends the other ([#153](https://github.com/igorxciv/temper/issues/153)). So until now, Start in Temper ended an Apple Workout the owner had started. The owner finds that too much. A workout they started keeps running, even though Temper's Watch screen then can't run beside it. No API lets two apps' sessions run at once, or puts Temper's above Apple Workout's, so leaving it running is the only option.

No API reports another app's session either. When the iPhone opens the Watch at Start, a Watch with no session of its own counts the heart-rate readings Health got in the last minute (`OtherWorkout`). Under any workout session Apple Watch measures every few seconds, and outside one every few minutes. Five or more readings means a workout is running: the Watch starts no session, and says "Another Workout Is Running" until it goes to the background. The Workout runs on, on the iPhone, as it does with no Watch.

## Amendment: Take Over Apple Watch

On the devices, losing control from the Watch proved worse than losing Apple Workout. So Settings on the iPhone has a switch, Take Over Apple Watch, for someone with an Apple Watch. On, the Watch skips the check and starts its session, which ends a running Apple Workout, as before this ADR. It's off by default, so a workout the owner started keeps running until they choose otherwise.

The Watch decides before it hears from the iPhone, and the workout configuration the iPhone opens it with carries nothing of Temper's. So the switch goes ahead of time, as `WatchPreferences` in WatchConnectivity's application context. The Watch keeps the last one it got, and waits up to 2 s for its WatchConnectivity session at Start. A switch changed while the Watch can't be reached takes effect once it next gets the context.

## Consequences

- With another app's workout running, the Watch shows no Phase, heart rate or Zones, and doesn't tap the wrist. The iPhone's Live Activity still shows in the Watch's Smart Stack.
- A workout saves heart rate as series, one sample holding many readings, so the check counts readings, not samples. The first version counted samples that started in the last minute, which missed Apple Workout.
- Each check logs its count under subsystem `Temper`, category `OtherWorkout`, which Console shows from the paired Watch.
- The check is a guess from the pace of readings, and has not been run on a device. If Apple Workout saves its readings in batches, the Watch misses it and ends it as before. A workout ended less than a minute before Start can still look like it's running, so that Workout runs without the Watch. The device check should start Temper with Apple Workout running, and again just after ending it.
- Starting Apple Workout during a Temper Workout still ends Temper's session, as before. The Watch can't stop that.
- The check reads heart rate, which Temper already asks for. Without that grant it counts nothing, and the Watch starts its session as before.
