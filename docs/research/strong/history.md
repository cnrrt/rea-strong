# History

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032) on the Android 14 emulator, with one saved workout (#10). The sections below describe the app unless a heading says "help center".

## Terms
- History: the tab listing past workouts.
- Best set: the one set per exercise shown on a history card.
- 1RM: estimated one-rep maximum.
- Exercise detail: one exercise's screen, with the tabs About, History, Charts and Records.

## History tab
Workouts are grouped under month headings, each with a workout count. A card shows the name, date and time, every exercise with its set count and best set, the duration, total volume and number of PRs.

| Control | What it does |
|---|---|
| Calendar button | opens a scrolling month calendar with a check mark on days that have a workout. Tapping a marked day returns to the list |
| Crown button | the paid-plan screen (not opened) |
| Card | opens the workout |

## One workout
It lists each exercise with every saved set. Barbell and dumbbell sets have a 1RM column. Badges under a set name the records it set (1RM, Vol., Weight, Reps, Duration, Pace, Distance).

| Control | What it does |
|---|---|
| Share button | not pressed |
| Menu, "Edit workout" | opens the saved sets in the workout editor, with X to discard and a check mark to save |
| Menu, "Save as workout template" | asks for a name, prefilled with the workout's name |
| Menu, "Delete" | asks for confirmation and warns that it cannot be undone |
| "Perform Again" | starts a workout with the same sets and values ([start-from-template.md](start-from-template.md)) |

In the editor, the menu beside the name has "Edit workout name", "Adjust start/end time" and "Add note". The time dialog has an automatic timer switch, off for a finished workout, plus the duration, start time and end time. The start time opens a date picker with a time field.

The three 1RM values seen (95 lb for 8 reps gives 118, 135 for 5 gives 152, 30 for 10 gives 40) match the Brzycki formula, weight × 36 / (37 − reps), which the help center also names.

## Exercise detail
Opened here from the Exercises tab.

| Tab | Shows |
|---|---|
| About | pictures or video, instructions, body part, category, rest timer settings and weight unit |
| History | one card per workout that included the exercise, with its sets, 1RM and badges |
| Charts | best set by estimated 1RM, best set by weight, total volume and best set by reps, all locked in the free version |
| Records | estimated 1RM, max volume and max weight, a button for the records history (not pressed), and a table of best and estimated weight for each rep count |

## Package fact
The app asks for Health Connect permission to write exercise sessions and active calories, to read and write weight and body fat, and to read nutrition. Inferred: finished workouts can be sent to Health Connect.

## Help center
These points were not tried in the app. The pages date from 2021 to 2026.

- Pinned notes belong to the exercise and do not show on a past workout.
- Settings can count history from a chosen date, and export a CSV file that Strong cannot import back.
- Records skip sets over 12 reps. A custom exercise can be renamed or its data moved to another one.

## Not observed
- A list with several workouts or months.
- Saving an edit, saving as a template, and deleting.
- The app's settings, data export and sharing.
- Charts, which need the paid plan.

## Sources
- Help center article 249, on editing a past workout (updated 2022-02-22). Its web address is left out because it repeats the article's title.
- https://help.strongapp.io/article/105-about-templates (2021-05-20)
- https://help.strongapp.io/article/134-about-notes (2023-03-06)
- https://help.strongapp.io/article/237-about-exercise-detail (2021-02-08)
- https://help.strongapp.io/article/216-exercise-records-screen (2021-02-25)
- https://help.strongapp.io/article/133-1rm
- https://help.strongapp.io/article/250-can-i-reset-my-workout-history (2026-01-14)
- https://help.strongapp.io/article/235-export-workout-data (2021-04-27)
