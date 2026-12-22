# Firebase: feedback and crash reports (build 2)

Checked against Google's pages on 22 December 2026; menus move from time to
time. Free plan, no payment card. You sign in and accept Google's terms yourself.
Nothing secret goes into git: the two project files below are ignored by it.

## 1. Make the project

1. Open console.firebase.google.com and create a project named **DriveSaathi**.
2. **Google Analytics: off.** We told Play and the drivers that there is none.

## 2. Add both apps

Do this twice (Project overview > Add app > Android):

| App | Package name | Put its `google-services.json` here |
|---|---|---|
| DriveSaathi | `com.drivesaathi.app` | `android/app/src/prod/` |
| DriveSaathi Dev | `com.drivesaathi.app.dev` | `android/app/src/dev/` |

Skip the steps about code ("Add Firebase SDK"): that is done. Both files must
be there, or the build leaves Firebase out and feedback says it was not sent.

## 3. Feedback (Firestore)

1. Build > Firestore Database > Create database > Standard. Place:
   **asia-south1 (Mumbai)**, near Pakistan and the Gulf. It can never be moved.
2. Start in **production mode**.
3. Rules tab: paste all of `firebase/firestore.rules` and press Publish.
   Then nobody can read, change or delete a message through the internet.
4. Messages appear under Data > `feedback`.

Try it: build the dev app, send feedback, and look for it there.

## 4. Crash reports (Crashlytics)

Open Release & Monitor > Crashlytics. It starts by itself with the first
report. In the dev app: Settings > **Make a test error**, close the app, open
it again and wait a few minutes. The report must show `SqliteException code
1299` and must **not** show the number plate LEA-1234.

## 5. App Check: only the real app may send

1. Play Console > App integrity > Play Integrity API: link the Firebase
   project (it is also a Google Cloud project).
2. Firebase > App Check > Apps > DriveSaathi > **Play Integrity**. It asks for a
   SHA-256: Play Console > Test and release > App integrity > App signing key
   (Google's key, not our upload key).
3. DriveSaathi Dev > Manage debug tokens. The number is in the phone's log the
   first time the dev app sends feedback (search for "debug secret").
4. **Do not press Enforce yet.** Install build 2 **from Play**, send feedback,
   and wait until App Check > APIs > Cloud Firestore shows "verified" requests.
   Only then press Enforce for Cloud Firestore. Earlier, it would lock out
   every tester.
5. Send feedback once more from the Play app and from the dev app.

## 6. What you have to do later

- Answer deletion requests within 30 days: find the message under Data and
  delete it there.
- Once a month, delete feedback older than the time written in the privacy
  policy. Firestore can do this by itself only on the paid plan.
- Google deletes crash reports after about 90 days.

## For developers

The rules have their own tests, on a server on your own computer (Node 20 or
later and Java 21):

```bash
cd firebase && npm ci && npm test
```

To try the dev app against it, run `npm run serve` there and build with
`--dart-define=FIRESTORE_TEST_SERVER=10.0.2.2:8085` (emulator). The store app
ignores this setting.
