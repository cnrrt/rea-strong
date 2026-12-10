# Rest timer

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032) on the Android 14 emulator (#10). The sections below describe the app unless a heading says "help center".

## Terms
- Rest timer: a countdown attached to a set. A thin line under the set shows its length.
- Work set, Warm up, Drop set: the three set kinds that each have their own default length per exercise.

## Screens and steps
1. Completing a set that has a rest time starts the countdown. The line under the set turns into a bar that drains and shows the time left.
2. Tapping the bar opens a panel at the bottom of the screen. In one case, right after typing an effort rating and completing the set, the panel opened by itself.
3. When the rest ends or is skipped, the line turns green and the weight field of the next set takes focus with the number pad open and the value selected.

Defaults for a new exercise were 2:00 for work sets and 0:00 for warm-up and drop sets, so a warm-up set got no timer. The length under a single set is an editable field, and the number pad's "Next" stops on it.

## Controls
| Control | What it does |
|---|---|
| Line under a set | edits that set's rest length |
| Running bar | opens the panel |
| "Pause" / "Resume" | holds and restarts the countdown |
| Plus | adds 30 seconds |
| Minus | shortens the rest (the step was not measured) |
| "Reset" | not pressed |
| "Skip" | ends the rest now |
| Keyboard button | hides the panel |
| Clock button in the top bar | one tap during a rest changed nothing visible |
| "Delete Timer" in the set number menu | removes that set's timer (not pressed) |
| "Update rest timers" on an exercise, or Rest Timer Settings in its preferences | sets the lengths for work, warm-up and drop sets, with a button to save them for the exercise. New sets get them |

## Outside the app
During a workout Strong keeps an ongoing notification.

- Between rests it shows the exercise, the elapsed time, the next set's values with its position, and a "Complete set" action.
- During a rest it shows the next exercise and its values, a countdown with a progress bar, and the actions "Pause", "Skip rest timer" and "+30 sec".

A rest ran out while the home screen was in front. The log shows Strong taking audio focus and playing a sound of about two seconds, and the notification went back to its between-rests form.

## Package facts
- The app declares a notification channel with the id `channel_rest_timer`, shown to the user as "Workout", with high importance and the system's default notification sound.
- It asks for permission to post notifications, schedule exact alarms, vibrate, hold a wake lock and run a foreground service, including a media playback one.

## Help center
These points were not tried in the app. The rest timer page was last updated on 2021-02-08, and the templates page on 2021-05-20.

- The app's settings under "Rest Timer" change the sound and other behavior, including opening a full-screen timer by default.
- The timer is not available while editing a template.

## Not observed
- A rest ending with the app in front, or with the phone locked.
- The sound and vibration themselves (only the log was read).
- The app-wide rest timer settings.
- Rest after a drop set, and in a superset.

## Sources
- https://help.strongapp.io/article/231-rest-timer
- https://help.strongapp.io/article/105-about-templates
