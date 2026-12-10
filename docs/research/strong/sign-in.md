# Sign-in screens

Observed on 2026-12-10 in Strong v6.3.1 (version code 603032, package `io.strongapp.strong`) on the Android 14 emulator (#10). The sections below describe the app unless a heading says "help center".

Strong stops at sign-in until the person signs in. Neither the welcome screen nor the sign-up screen has a control that skips it.

## Welcome screen
The first screen after launch. A full-screen photo with a greeting and a one-line slogan, and the app version and build number at the bottom.

| Control | What it does |
|---|---|
| "Register" | opens the sign-up screen |
| "Log in" | not opened |
| "Continue with Google" | opens Google's account sheet |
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

## Signing in with Google
The throwaway Google account from the emulator's Play Store was used (#38).

1. "Continue with Google" opens a sheet from Google that lists the accounts on the device, with a "Continue" button.
2. A second sheet says which profile data Strong receives (name, email address, profile picture), links Strong's privacy policy and terms, and has a button to continue as that account.
3. Strong then opens on the Workout tab. No onboarding screens appeared.

On the first try the app came back to the welcome screen with a short message at the bottom and stayed signed out. The cause is not known. Pressing "Continue with Google" a second time signed in without showing either sheet. Google asked for no further check.

## Help center
Strong asks every user to sign up before using the app, and the account is what syncs workouts between phones and lets a person share a workout or template (https://help.strongapp.io/article/143-strong-account, last updated 2021-09-21).

## Not observed
- The log-in screen, and the username, Facebook and Apple paths.
- Signing out, and what the app keeps on the device afterwards.
