# Previous values beside a set

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032) on the Android 14 emulator (#10). The account had one saved workout. The sections below describe the app unless a heading says "help center".

## Terms
- Previous: the column between the set number and the value fields, in workouts and in the template editor.

## What the column shows
- What was logged the last time, written like "135 lb × 5", with "@ 8" after it if the set had an effort rating and "[W]" if it was a warm-up. A timed set shows the time, and a bodyweight set without added weight shows its reps.
- A grey dash where nothing was saved. That covers a new exercise, a set beyond the number done last time, and a set that was filled in but never ticked before the workout was finished.

## Which earlier set is shown
- The values follow the exercise across templates. A template that had never been performed (the Legs example) showed the squat sets saved from another template.
- Sets match by kind and order. A warm-up row shows the last warm-up, and the first work set shows the last first work set. Retagging a row as a warm-up changed what it showed, and the rows below shifted to match.

## Controls
| Control | What it does |
|---|---|
| Previous value | copies it into the set's fields |
| Check mark on a set with empty fields | stays greyed and does nothing, even when the column has a value |

The column does not fill the fields by itself. Starting values come from the template ([start-from-template.md](start-from-template.md)). The text is light grey when the fields already hold the same values and dark when they differ (inferred from the rows seen).

## Related
Each exercise also has a focus metric that compares one total with the last time ([log-set.md](log-set.md)).

## Help center
The pages read on 2026-12-10 do not describe this column. The focus metric page covers the comparison above.

## Not observed
- Which workout wins when an exercise has several saved ones, for instance the last one overall or the last one from this template.
- Drop and failure sets, supersets, and the column's form for assisted, added-weight and distance sets.
- Whether tapping a value also copies its effort rating.

## Sources
- https://help.strongapp.io/article/226-focus-metric
- https://help.strongapp.io/article/177-update-template
