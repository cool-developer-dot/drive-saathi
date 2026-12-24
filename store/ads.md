# Ads: setting up AdMob

Checked against Google's pages on 24 December 2026. You open the account,
type in payment details and accept Google's terms yourself.

Until the three numbers from step 2 are in the app, the store app shows no ads,
asks no consent question, has no vehicle limit and does not offer Pro. The dev
app always shows Google's test ads.

## 1. Account and app

1. Open admob.google.com with the Google account you use for Play Console.
2. Apps > Add app > Android > "No, it is not listed yet". Name: DriveSaathi.
   After the app is public on Google Play, open it again in AdMob and link it
   to its Play page. Google reviews it then; before that, few ads come.

## 2. The three numbers

| Make this in AdMob | Name | Looks like | Goes to |
|---|---|---|---|
| the app itself (App settings > App ID) | DriveSaathi | `ca-app-pub-…~…` | `storeApp` |
| Ad units > Banner | Small ad | `ca-app-pub-…/…` | `storeBanner` |
| Ad units > Rewarded, reward: 1 vehicle | One more vehicle | `ca-app-pub-…/…` | `storeRewarded` |

Put them in `lib/app/ad_ids.dart`. They are not secret: you can also send them
in the chat. **No interstitial ads** (the full-screen kind): the plan says no.

## 3. The consent question (Europe, UK, Switzerland)

Privacy & messaging > European regulations > Create message.

- App: DriveSaathi. Languages: English, and Arabic if it is offered.
- User choices: **Do not consent: on**.
- Targeting: countries subject to GDPR.
- Privacy policy: the address of your privacy page.
- Publish. Without a published message, drivers there get no ads at all.

If you offer the app in the USA, also make the "US state regulations" message.
The app shows Google's form by itself, and Settings > **Ad choices** opens it
again where the law asks for that.

## 4. Which ads may appear

- Blocking controls > Sensitive categories: block gambling, dating, alcohol,
  "get rich quick" and politics.
- The app itself allows only ads rated PG (for general audiences) or milder.

## 5. app-ads.txt (shows that the ads are really yours)

1. Put a text file named `app-ads.txt` at the top of your website, so that
   `https://your-website/app-ads.txt` opens it. It has one line. Copy it from
   AdMob > Apps > app-ads.txt; it looks like this, with your own number:

   `google.com, pub-0000000000000000, DIRECT, f08c47fec0942fa0`

2. Play Console > Grow users > Store presence > Store settings: type in the
   same website address.

## 6. Before the build with ads goes to Play

1. Privacy page: put `store/privacy/build-3/index.html` online first.
2. Play Console: the answers in the "Complete app" column of
   `store/play-console.md` (ads, advertising ID, Data safety, trader status).
3. `python3 tool/check_store_build.py --upload …` must be all ok, without the
   note "ads are not set up". It refuses a build with only some of the numbers.

## 7. Every day

- **Never tap your own ads**, and do not ask friends to. Google closes accounts
  for that. To look at ads, use the dev app.
- Where ads show can be changed without a new version: Firebase > Remote
  Config, `ads` (see `store/firebase.md`).
- Do not link AdMob to Firebase or Google Ads. The privacy page and the Data
  safety answers are written for apps that are not linked.

## Where the app shows ads

One small ad, marked "Ad", at the very bottom of Home, in the History list and
below the lists in Vehicles and Reminders. Never above or between the numbers
on Home, on a form, or right after saving. A short video plays only when the
driver taps "Watch an ad" to add a vehicle after the third.
Without internet, or when Google has no video, the extra vehicle is free.

Phones with Android 9 or older get videos but no small ads: on all test phones
of that age the small ad stayed an empty box (24 December 2026).
