# Finishing a workout

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032) on the Android 14 emulator (#10). The sections below describe the app unless a heading says "help center".

## Terms
- Finish: ends the workout and saves it.
- Cancel Workout: throws the workout away.
- PR: a personal record set during the workout.

## Screens and steps
1. "Finish" at the top right asks for confirmation, with "Cancel" and "Finish". It gave no warning about sets left unticked.
2. A congratulations screen counts the person's workouts.
3. If the workout differs from its template, a dialog over that screen says what would change and offers the choices below.
4. The summary has an X to close, a share button, and a card with the workout's name, date and time, each exercise with its set count and best set, the duration, the total volume and the number of PRs.

Only ticked sets are saved. An empty set and a filled but unticked set were both dropped, and an exercise left with no sets vanished from the saved workout. Warm-up sets are saved but left out of the card's set count.

## Template choices
| Choice | What it does |
|---|---|
| "Update Values Only" | writes the workout's values into the template's sets (not pressed) |
| "Update Template and Values" | also removes exercises that were not done (not pressed) |
| "Keep Original Template" | leaves the template as it was |

## Volume
The saved total was 6265 lb. It matches weight times reps summed over work sets, with each dumbbell weight doubled, bodyweight added to or subtracted from the added or assisting weight, and warm-up, timed and distance sets left out. The bodyweight that fits is 70 kg, and the account had none recorded (inferred from this one total).

## Discarding
"Cancel Workout" at the bottom of the workout asks for confirmation and warns that it cannot be undone.

## Help center
These points were not tried in the app. The pages date from 2021 and 2022.

- A workout started empty can be saved as a new template after finishing.
- "Update Template" replaces the template with the workout as done, and shows in red when that removes something.
- A setting hides the template prompt.

## Not observed
- Finishing a workout that has no ticked set, or one started empty.
- Finishing while a rest timer runs.
- The effect of either update choice, and the share button.

## Sources
- https://help.strongapp.io/article/229-my-first-workout (updated 2022-02-14)
- https://help.strongapp.io/article/177-update-template (2021-05-26)
