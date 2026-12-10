# Sign-in screens

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032, package `io.strongapp.strong`) on the Android 14 emulator, on first launch (#10).

Strong stops here until the person signs in. Neither screen below has a control that skips sign-in, so none of the workout screens were observed. #38 asks the owner which account to use.

## Welcome screen
The first screen after launch. A full-screen photo with a greeting and a one-line slogan, and the app version and build number at the bottom.

| Control | What it does |
|---|---|
| "Register" | opens the sign-up screen (observed) |
| "Log in" | not opened |
| "Continue with Google" | not pressed |
| "Continue with Facebook" | not pressed |
| "Continue with Apple" | not pressed |

## Sign-up screen
| Control | What it does |
|---|---|
| Username field | text entry |
| Password field, with a show-password toggle | text entry; the toggle was not pressed |
| Email field | text entry |
| "Sign up" | not pressed |
| "Privacy policy" | beside a line saying that signing up accepts the policy; not opened |

## Reported by the help center
Strong asks every user to sign up before using the app, and the account is what syncs workouts between phones and lets a person share a workout or template (https://help.strongapp.io/article/143-strong-account, last updated 2021-09-21).

## Not observed
- What follows sign-in: onboarding, permission prompts, the tabs.
- The log-in screen, and the Google, Facebook and Apple paths.
