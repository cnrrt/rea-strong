# Logging a set

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032) on the Android 14 emulator (#10), with the default units (lb and miles). The sections below describe the app unless a heading says "help center".

## Terms
- Set: one row under an exercise. Columns are the set number, "Previous", the values, and a check mark.
- Set tag: an optional mark on a set, one of Warm up (W), Drop set (D) or Failure (F).
- RPE: an effort rating of a set, 6 to 10 in half steps.
- Focus metric: one measure per exercise that Strong compares with the last time.

## Screens and steps
1. Tap a value field. Strong's own number pad opens.
2. Type the value. "Next" moves from weight to reps, then to the rest time under the set if it has one, then to the next set.
3. Tap the check mark. The row turns green and its values lose their boxes. The rest timer starts ([rest-timer.md](rest-timer.md)).
4. Tapping the check mark again makes the row editable. The timer under it stops running.

The check mark is greyed and does nothing while a required value is missing.

## What each category records
The exercise library gives every exercise a category. A custom exercise picks one of the same list.

| Category | Fields | Seen with |
|---|---|---|
| Barbell, Dumbbell, Machine/Other | LB, Reps | Squat, Arnold Press, Lat Pulldown (Single Arm) |
| Bodyweight | (+LB) added weight, Reps | Chest Dip, Push Up, Pull Up |
| Assisted Bodyweight | (-LB) assistance, Reps | Pull Up (Assisted) |
| Reps Only | Reps | Flat Leg Raise (category inferred from the single column) |
| Cardio | MI., Time | Running |
| Duration | Time | Plank |

A bodyweight set can be completed with reps alone.

## Controls on a set and an exercise
| Control | What it does |
|---|---|
| Set number | opens a menu with the three tags, each with a "?" explanation, and "Delete Timer" |
| Check mark | completes the set |
| "Add Set" | adds a set. The button also shows the rest time the new set gets. In one case the new row showed the reps of the set above in lighter grey |
| Chart-like button beside the exercise name | picks the focus metric. For a barbell exercise the choices are total volume, volume increase, total reps and weight per rep |
| Exercise name | opens the exercise's detail screen ([history.md](history.md)) |
| "..." on an exercise (seen in the template editor) | add a note, add a sticky note, add warm-up sets, update rest timers, replace the exercise, create a superset, preferences, remove the exercise |

"Preferences" opens the exercise detail screen, which holds the rest timer settings and the weight unit for that exercise.

A set tagged as warm-up shows W in place of its number, the other sets renumber from 1, and it gets no rest timer by default. Drop set and Failure were not applied.

## Number pad
- Digits, a decimal point, backspace, a button that hides the pad, minus and plus steppers, and "Next".
- On a barbell weight field one key opens the plate calculator. In the free version it shows a paid-plan dialog.
- On a reps field the decimal point is gone and there is an RPE key. It opens a row of ratings from 6 to 10 with a "?" explanation. The chosen rating shows as a small number on the reps field, and later as "@ 8" in the "Previous" column.
- On a time field, digits fill minutes and seconds from the right (typing 135 gives 1:35).

## Adding exercises
"Add Exercise" opens a list with "Search", "Filter", "Sort by" and a menu (create an exercise, show archived ones). Each row has a picture, a name and a body part. Several rows can be selected and added with a check mark button, and with two or more selected a second button adds them as a superset. Creating an exercise asks for a name, photos or videos, a category and a body part.

## Per-side, timed and as-many-reps-as-possible sets
- **Per side.** Strong has no per-side mark, category or exercise setting that was seen. A one-arm exercise is its own library entry, such as Lat Pulldown (Single Arm), with one weight field and one reps field. For a dumbbell exercise the field holds the weight of one dumbbell and Strong doubles it in volume and in "Max weight" (30 lb for 10 reps counted as 600 lb of volume).
- **Timed.** The Duration category records a time that the person types. No stopwatch or countdown for the set itself was seen.
- **As many reps as possible.** No tag, category or setting for it was seen in the set menu, the exercise menu, the category list or the exercise preferences. Failure marks a missed rep and means something else.

The owner's v1 needs per-side and as-many-reps-as-possible sets ([decisions](../../decisions.md)), so their design cannot be copied from Strong.

## Help center
These points were not tried in the app. Most pages date from 2021 and 2022.

- Warm-up sets count in no chart or metric.
- Swiping a set deletes it. Dragging an exercise name reorders exercises.
- A Failure tag means one more rep was tried and missed. A Drop set is part of a run of sets done without rest.
- In a superset, "Next" jumps to the next set of the next exercise in the group, and grouped exercises show a vertical line at their left.

## Not observed
- Drop set and Failure sets, and supersets.
- Deleting and reordering sets and exercises.
- A set tagged warm-up on an exercise with a warm-up rest time above 0:00.
- Metric units.
- The app-wide settings, where a per-side or as-many-reps option could still exist.

## Sources
- https://help.strongapp.io/article/229-my-first-workout (updated 2022-02-14)
- https://help.strongapp.io/article/166-set-tags (2021-02-08)
- https://help.strongapp.io/article/230-about-rpe
- https://help.strongapp.io/article/98-supersets-and-circuits (2021-02-08)
- https://help.strongapp.io/article/226-focus-metric (2024-09-20)
- https://help.strongapp.io/article/101-how-are-dumbbell-exercises-counted (2021-02-08)
