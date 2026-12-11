# Starting a workout from a template

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032) on the Android 14 emulator, with a new account (#10). The sections below describe the app unless a heading says "help center".

## Terms
- Template: a saved list of exercises and sets that a workout starts from.
- My Templates, Example Templates: the person's own templates and the five that Strong ships (two "Strong 5x5" workouts, Legs, Back and Biceps, Chest and Triceps).
- Empty workout: a workout started without a template.

## Screens and steps
1. The app opens on the Workout tab, the middle one of five bottom tabs (Profile, History, Workout, Exercises, Measure).
2. Tapping a template card opens a preview of that template.
3. "Start Workout" on the preview opens the workout screen at once.
4. The first workout ever started brought up Android's prompt to allow notifications.
5. A template without rest times (the Legs example) brings up a dialog that offers to add the default rest timers. The choices are to add them, to cancel, or to stop asking.

## Workout tab
| Control | What it does |
|---|---|
| "Start an empty workout" | starts a workout without a template (not pressed) |
| "+" beside the Templates heading | opens the template editor for a new template |
| Folder button | creates a template folder (not pressed) |
| "..." beside the Templates heading | more template actions (not opened) |
| Template card | opens the preview |
| "..." on an own template card | Edit, Rename, Archive, Duplicate, Share, Delete |
| Search and crown buttons at the top | search, and the paid-plan screen (neither opened) |

A card shows the template's name, each exercise with its set count, and how long ago the template was last performed (a dash if never).

## Preview
The preview shows the name, the time since it was last performed, and one row per exercise with the set count, a picture, the body part and a "?" button for exercise help. A back arrow leaves it. The menu at the top right of an example template holds only "Duplicate".

## Template editor
A new template first shows a dialog that explains templates. The editor then has an X to discard, a check mark to save, the template name with a "..." menu (edit the name, add a note) and "Add Exercise". Exercises look as they do in a workout, with a lock in place of the check mark column. See [log-set.md](log-set.md) for the exercise library.

## The new workout
- The top bar has a chevron, a rest timer button, the elapsed time and "Finish".
- Under it are the workout name with a "..." menu, the elapsed time again, and the template's exercises in order. "Add Exercise" and "Cancel Workout" are at the bottom.
- Set fields start with the values the template holds. A field the template left blank starts empty.
- Values from the last time sit in their own column ([previous-values.md](previous-values.md)).
- Dragging the screen down shrinks the workout to a bar above the tabs with its name and elapsed time, and tapping the bar brings it back. Android's Back button also shrank it. One tap on the chevron did nothing.

A second way in is "Perform Again" on a past workout ([history.md](history.md)). It opens a workout holding that workout's exercises, sets, values and effort ratings.

## Help center
These points were not tried in the app. The pages were last updated between 2021 and 2023.

- Notes saved in a template are copied into the new workout.
- Archiving moves a template to an Archived folder instead of deleting it.
- The free version allows 3 templates of the user's own. The owner's plan has 4.
- The folder page says folders were iPhone only when it was written. The Android app now has the folder button.

## Not observed
- Starting an empty workout.
- Starting a workout while another one is in progress.
- Folders, archiving, sharing, and what happens at the free template limit.

## Sources
- https://help.strongapp.io/article/105-about-templates (updated 2021-05-20)
- https://help.strongapp.io/article/106-edit-template (2021-05-19)
- https://help.strongapp.io/article/107-organize-templates
- https://help.strongapp.io/article/134-about-notes (2023-03-06)
- https://help.strongapp.io/article/229-my-first-workout (2022-02-14)
