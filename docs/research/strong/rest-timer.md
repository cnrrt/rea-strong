# Rest timer

Not observed running in Strong. v6.3.1 stops at its sign-in screen ([sign-in.md](sign-in.md), #38). The behavior below comes from Strong's public help center, read on 2026-12-10 and restated here (page last updated 2021-02-08). The package facts were observed on the emulator.

## Terms
- Rest Timer: the countdown between sets.
- Full Screen mode: the timer's large view.
- Warm-up sets and working sets: each can have its own rest time.

## Screens and steps
1. Completing a set starts the timer. The default for every exercise is 2:00.
2. While it runs, the timer shows at the top left of the workout screen.
3. Tapping it opens the full screen view, where the duration can be changed or the rest ended early.

## Controls
| Control | What it does |
|---|---|
| Timer button | starts the timer by hand |
| Running timer | opens the full screen view |
| "Skip" in the full screen view | ends the rest now |
| Duration control in the full screen view | changes the running timer's length |
| More (...) on an exercise | sets that exercise's rest times, warm-up and working sets separately |
| Settings, then "Rest Timer" | changes the sound and other timer behavior, including opening full screen by default |

The timer is not available while editing a template.

## Package facts (observed)
- The app declares a notification channel with the id `channel_rest_timer`, shown to the user as "Workout", with high importance and the system's default notification sound.
- It asks for permission to post notifications, schedule exact alarms, vibrate, hold a wake lock and run a foreground service, including a media playback one. Inferred: the timer can alert while the app is in the background.

## Not observed
- The countdown's layout, the step size for changing its length, and what happens at zero.
- Behavior with the app in the background or the phone locked, and the notification's content.
- Whether the timer starts after warm-up and drop sets, and what unticking a set does to it.
- Behavior in a superset.

## Sources
- https://help.strongapp.io/article/231-rest-timer
- https://help.strongapp.io/article/105-about-templates
