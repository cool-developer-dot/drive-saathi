# Firebase and Google Drive

Feedback, crash reports, usage counts, fuel prices and automatic backup.
Checked against Google's pages on 24 December 2026; menus move from time to
time. Free plan, no payment card. You sign in and accept Google's terms yourself.
Nothing secret goes into git: the two project files below are ignored by it.

## 1. Make the project

1. Open console.firebase.google.com and create a project named **DriveSaathi**.
2. **Google Analytics: on.** Make a new Analytics account. Country: yours. Turn
   **off** every "data sharing" box: the privacy page says the counts are only
   for us.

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
4. **Do not press Enforce yet.** Install the app **from Play**, send feedback,
   and wait until App Check > APIs > Cloud Firestore shows "verified" requests.
   Only then press Enforce for Cloud Firestore. Earlier, it would lock out
   every tester.
5. Send feedback once more from the Play app and from the dev app.

## 6. Usage counts (Analytics)

In analytics.google.com > Admin:

- Data collection > **Google signals: off**.
- Data retention > event data: **2 months** (the privacy page says so).
- Product links: do **not** link Google Ads or AdMob.

The app counts five steps and nothing about their content: `first_log`,
`second_full_fill_up`, `week_with_log`, `reminder_created`, `backup_done`. Mark
`second_full_fill_up` as a key event: a driver who gets there has seen a real
mileage. In the EEA, the UK and Switzerland nothing is counted until the driver
switches it on; elsewhere Settings has the switch.

## 7. Fuel prices and ad places (Remote Config)

Run > Remote Config > Create configuration. Two parameters, type **JSON**:

`fuel_prices`: the official price per litre (petrol, diesel, lpg), kg (cng) or
kWh (electric), and the day it last changed. Add only prices you have checked
on an official page.

```json
{
  "PK": {
    "currency": "PKR",
    "petrol": {"price": 0.00, "since": "2026-12-16"},
    "diesel": {"price": 0.00, "since": "2026-12-16"}
  },
  "AE": {
    "currency": "AED",
    "petrol": {"price": 0.00, "since": "2026-12-01"}
  }
}
```

Put the real prices where it says 0.00: the app ignores a price of zero, a
wrong date and an unknown fuel. Prices in Pakistan usually change on the 1st
and 16th, in the Emirates on the 1st: change them here on the same day. A country that is not here simply has no price button.

`ads`: where the small ad may show, and how many vehicles are free.

```json
{"dashboard": true, "history": true, "vehicles": true, "reminders": true, "free_vehicles": 3}
```

`false` hides the ad in that place. `free_vehicles` can go up, never below 3.
Press **Publish changes** after every edit. Phones ask at most
twice a day.

## 8. Automatic backup (Google Drive)

The Firebase project is also a Google Cloud project. At
console.cloud.google.com, choose it at the top, then:

1. APIs & Services > Library > **Google Drive API** > Enable.
2. Google Auth Platform > Branding: app name DriveSaathi, your support email,
   the address of your privacy page.
3. Audience: **External**, then **Publish app** ("In production"). Left on
   "Testing", only 100 named people can use it.
4. Data access > Add scopes > only `.../auth/drive.appdata`. Google lists it as
   non-sensitive, so no long review. For the app's name and picture on Google's
   screen there is a short, optional "brand verification".
5. Clients > Create client > **Android**, once for each row:

| Package name | SHA-1 from |
|---|---|
| `com.drivesaathi.app` | Play Console > App integrity > App signing key (Google's key) |
| `com.drivesaathi.app` | the upload key, only to try a build that is not from Play |
| `com.drivesaathi.app.dev` | the command below, on the computer that builds the dev app |

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android | grep SHA1
```

A wrong or missing SHA-1 shows up as "This did not work with Google Drive"
when a driver turns the backup on. Try it: Settings > Backup and restore > turn on automatic backup,
back up now, then restore on a second phone with the same Google account.

## 9. What you have to do later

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
