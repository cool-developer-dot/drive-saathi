# Play Console: every answer, and the steps to the closed test

Checked against Google's help pages on 22 and 24 December 2026. Google changes
its forms, so read them again on the day of the first upload. You press Submit
and Publish yourself.

| Version | What it is | Needs first |
|---|---|---|
| Build 1, `0.9.0 (1)` | the offline app | only the developer account |
| Build 2, `0.9.0 (2)` | with feedback and crash reports | Firebase |
| Complete app, `0.9.0 (3)` | with Drive backup, usage counts, fuel prices, ads and Pro | Firebase; for ads also AdMob (`store/ads.md`) and Pro (`store/pro.md`) |

**Which one goes up first?** The 14 days of testing count for any version, so
start with the one that is ready. Build 1 can go up on the day the account is
open; the complete app can follow as an update during the 14 days. If Firebase
and AdMob are ready by then, skip builds 1 and 2 and start with the complete app.

## Before you start

| Needed | Where it goes |
|---|---|
| Developer account (personal, US$25 once, ID check) | play.google.com/console |
| Support email, verified by Google | the account, the store page, the app, the policy |
| Privacy policy online: `store/privacy/build-1`, `-2` or `-3/index.html`, the same number as the build | your website, open to everyone, no sign-in, not a PDF |
| Upload key | `bash tool/create_upload_key.sh`, once; keep two copies |
| Emails of 12 or more testers, better 15 to 20 | typed into Play Console only, never into this project |

**Trader status (new, and required when the account is opened).** Google asks
if you are a "trader" under EU and UK law. This is your own legal answer; I
cannot give it for you. What Google says:

- A trader earns or means to earn from the app (paid app, purchases, ads), or
  runs it as a business. A hobby is usually not a trader.
- If you do not offer the app in the EU, EEA or UK, you can answer non-trader.
- For a trader with a personal account, **address and phone number are shown
  to everyone** on Google Play from 1 March 2027.
- A false "non-trader" can get the account closed. The answer can be changed
  later, and must be when things change. **The complete app has ads and Pro, so
  it is meant to earn money: look at this answer again before it goes up.**

## 1. Create the app

| Field | Answer |
|---|---|
| App name | DriveSaathi: Fuel & Car Costs |
| Package name | `com.drivesaathi.app` (can never be changed) |
| Default language | English (United States) |
| App or game | App |
| Free or paid | Free (a free app can never become paid) |
| Contact email | your support email |
| Developer Program Policies, US export laws, Play App Signing terms | read and accept yourself |

Play App Signing: choose **Google-generated app signing key**. Google then
keeps the key that phones check. Our upload key only proves that an upload is
from you, and Google can replace it if it is lost.

## 2. App content (Monitor and improve > Policy and programs > App content)

| Form | Build 1 | Build 2 | Complete app | Why |
|---|---|---|---|---|
| Privacy policy | address of the build-1 page | same address, build-2 page put there first | same address, build-3 page put there first | the About screen opens the same page |
| Ads | No | No | **Yes** | Google AdMob |
| Sign-in details | nothing is restricted | same | same | no account, every screen opens |
| Target age | **18 and over** only | same | same | made for drivers |
| Could it appeal to children? | No | No | No | no characters, games or rewards |
| Content rating | see 3 | same | **fill it in again** | Pro is a digital purchase |
| Data safety | see 4 | see 4 | see 4 | |
| Government app | No | No | No | |
| Financial features | "My app doesn't provide any financial features" | same | same | it only writes down costs; no loans or advice |
| Health | "My app does not have any health features" | same | same | |
| Advertising ID | No | No | **Yes**: "Advertising or marketing" and "Fraud prevention, security, and compliance" | AdMob uses it; usage counts do not |
| Trader status for this app | same answer as the account | same | look again | ads and Pro |

If the complete app goes up **before** AdMob is set up, it shows no ads. Still
answer as in the last column: the ad code and its permission are inside.

## 3. Content rating questionnaire

Category: **Utility, productivity, communication or other** (not a game, not
social). Email: your support email.

Answer **No** to all of these: violence, fear, sexual content, bad language,
drugs, alcohol or tobacco, gambling, buying digital goods, sharing your
location with others, users talking to or sharing content with each other,
open web browsing. In build 2 feedback goes only to you, never to other users,
so the answers stay the same.

**Complete app:** "buying digital goods" becomes **Yes** (Pro, bought once, no
random items). Everything else stays No.

Expected result: the lowest rating (3+ / Everyone).

## 4. Data safety

"Collect" means that data leaves the phone. Google does not count what stays
on the phone, a file the driver shares on their own, or Android's backup into
the driver's own Google account.

**Build 1.** Does the app collect or share any user data? **No.**
Proof: the app has no internet permission (`store/permissions.txt`).

**Build 2.** Change this *before* build 2 goes to the closed test.

| Question | Answer |
|---|---|
| Collects or shares user data? | Yes, collects |
| All data encrypted in transit? | Yes |
| Can people ask for deletion? | Yes, by email |
| Shared with third parties? | No. Google Firebase stores it for us as a service provider |

| Data type | Collected | Needed or optional | Purpose |
|---|---|---|---|
| Personal info > Email address | Yes | Optional | Developer communications |
| Personal info > Phone number | Yes | Optional | Developer communications |
| App activity > Other user-generated content (the message) | Yes | Optional | App functionality, Developer communications |
| App info and performance > Crash logs | Yes | Optional (switch in Settings) | Analytics (Google's word for finding and fixing faults) |
| App info and performance > Diagnostics | Yes | Optional | Analytics |
| Device or other IDs (Firebase installation number) | Yes | Optional | Analytics |

In build 2, none of it is "processed ephemerally": it is stored. Everything else is **No**:
location, contacts, photos, files, money details, health, web history.
Vehicles, plates, costs and notes never leave the phone.

Proof: `test/data/crash`, `test/data/feedback` and `test/platform` check what
is sent; `firebase/rules.test.js` checks what the server accepts. The app does
not report every start (`firebase_sessions_enabled` is off). Build 2 has no
Analytics.

**Complete app.** Change this *before* it goes to any tester. Everything from
build 2 stays, and this comes on top:

| Question | Answer |
|---|---|
| Collects or shares user data? | Yes, collects **and shares** (ads) |
| All data encrypted in transit? | Yes |
| Can people ask for deletion? | Yes, by email |

| Data type | Collected | Shared | Needed or optional | Purpose |
|---|---|---|---|---|
| Location > **Approximate location** (worked out from the internet address) | Yes | Yes (ads) | Needed | Advertising or marketing, Analytics, Fraud prevention |
| App activity > **App interactions** | Yes | Yes (ads) | Needed | Advertising or marketing, Analytics, Fraud prevention |
| App info and performance > **Crash logs** | Yes | Yes (ads) | Needed | Advertising or marketing, Analytics, Fraud prevention |
| App info and performance > **Diagnostics** | Yes | Yes (ads) | Needed | Advertising or marketing, Analytics, Fraud prevention |
| **Device or other IDs** (advertising ID, installation numbers) | Yes | Yes (ads) | Needed | Advertising or marketing, Analytics, Fraud prevention |
| Financial info > **Purchase history** (that Pro was bought) | Yes | No | Optional | Analytics, App functionality |
| Personal info > **Email address** | Yes | No | Optional | Developer communications |
| Personal info > **Phone number** | Yes | No | Optional | Developer communications |
| App activity > **Other user-generated content** (the message) | Yes | No | Optional | App functionality, Developer communications |

- Google's ad code makes its own crash logs, so these rows are "needed" even
  though our own crash reports and usage counts have a switch.
- **Google Drive backup is not on the list.** The driver starts it, the copy goes
  into the driver's own Google account, and we cannot open it. Google does not
  count what a person sends to their own place on purpose. The account's email
  address stays on the phone.
- **Card numbers** are not on the list either: Google Play takes the payment
  under its own policy, and the app never sees them.
- Vehicles, plates, costs and notes are still sent to nobody.

Where these come from: Google's own lists for AdMob
(developers.google.com/admob/android/privacy/play-data-disclosure), Analytics
(support.google.com/analytics/answer/11582702) and Firebase
(firebase.google.com/docs/android/play-data-disclosure). Proof:
`test/platform/android_manifest_test.dart` (no advertising ID for usage counts,
nothing sent before the app allows it), `test/data/statistics`,
`test/data/drive` and `test/widget/ads_and_pro_test.dart`.

The form describes all versions people can get at that time. While several
builds are being given out, use the answers of the newest one.

## 5. Store page

Texts and pictures are in `store/listing/`: English is the default, then add
Urdu (`ur`) and Arabic (`ar`) under Manage translations. Long description:
`full_description.txt` for builds 1 and 2, `full_description_complete.txt` for
the complete app (with Drive backup, ads and Pro). Picture `phone_7_drive` is
for the complete app only. Icon:
`store/icon/store-icon-512.png`. Picture descriptions:
`store/listing/alt_text.md`. Category: **Auto & Vehicles**.

## 6. First upload: internal test

1. Test and release > Testing > Internal testing > Testers: make a list with
   only your own Google account. Do **not** put the 12 testers here: a person
   in the internal test cannot get the closed test until they leave it.
2. Create new release and upload `app-prod-release.aab`.
3. Release name: the version, for example `0.9.0 (1)`. Notes: "First test
   version."
4. Roll out. Open the link on the Galaxy A17, join, and install from Play.
5. We check the installed app together before going on.

## 7. Closed test

1. Finish everything on the Dashboard under "Set up your app".
2. Closed testing > Alpha > Countries: every country where a tester's Google
   account is. Leave out the EU, EEA and UK unless you want them (see Trader
   status).
3. Testers: make a list and type in the emails. Feedback address: your support
   email.
4. Create the release: "Add from library", the same build. Send for review.
5. When Google approves, copy the join link and send it with the guide in
   `store/testers/`.

**The 14 days** start when the 12th person has joined, not when you upload,
and those 12 must stay joined 14 days in a row. A person who leaves starts
again. Then: Dashboard > Apply for production, with answers about the test.
Google usually needs up to 7 days. Keep a note of what testers tell you and
what was changed: the form asks for it. New builds during the 14 days are fine.

## 8. Every later upload

1. Raise the number after `+` in `pubspec.yaml` **and** in
   `lib/app/app_version.dart` (a test checks that they match). Play refuses a
   number it has seen before.
2. Both `google-services.json` files must be in place (`store/firebase.md`).
   Then build. The first part lets Crashlytics show real code names:
   `ORG_GRADLE_PROJECT_sendCodeNames=true flutter build appbundle --release --flavor prod -t lib/main_prod.dart`
3. `python3 tool/check_store_build.py --upload build/app/outputs/bundle/prodRelease/app-prod-release.aab`
4. Compare the Data safety answers above with the app.

## Google rules coming in 2027

- 1 February: trader status must be answered, or updates are blocked.
- February: limits on memory, and code shrinking for apps with more than 10 MB
  of Android code. Ours is far smaller and is already shrunk.
- April: new quality rules for large and folding screens, with extra pictures.

## Google's pages

- App content: support.google.com/googleplay/android-developer/answer/9859455
- Data safety: support.google.com/googleplay/android-developer/answer/10787469
- Trader status: support.google.com/googleplay/android-developer/answer/17594752
- 12 testers, 14 days: support.google.com/googleplay/android-developer/answer/14151465
- Internal and closed tests: support.google.com/googleplay/android-developer/answer/9845334
