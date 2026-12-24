#!/usr/bin/env python3
"""Writes the privacy policy as one web page in English, Urdu and Arabic.

    python3 store/privacy/make_policy.py

There are three editions, because the policy must say what the app really does:
  build-1/index.html  the offline app
  build-2/index.html  the app that can send feedback and crash reports
  build-3/index.html  the complete app: Google Drive, usage counts, Pro and ads
Put the right one online before that build reaches any tester.

The name, date and storage time come from store/details.json, and the email
from lib/app/app_links.dart. Whatever is not decided yet is marked yellow.
"""
import html
import json
import pathlib
import re

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
details = json.loads((ROOT / "store/details.json").read_text())
email = re.search(
    r"supportEmail = '([^']+)'", (ROOT / "lib/app/app_links.dart").read_text()
)[1]


def fact(value, missing):
    if value is None or "example.com" in str(value):
        return f"<mark>[{missing}]</mark>"
    return html.escape(str(value))


FACTS = {
    "operator": fact(details["operator"], "YOUR NAME OR BUSINESS"),
    "date": fact(details["policy_date"], "DATE"),
    "email": f'<bdi>{fact(email, "SUPPORT EMAIL")}</bdi>',
    "months": fact(details["feedback_kept_months"], "12 – PLEASE CONFIRM"),
}

# Each part: heading, then paragraphs; a list inside is a bulleted list.
# "1", "2" and "3" at the front keep a paragraph for those builds only.
TEXT = {
    "en": {
        "name": "English",
        "title": "DriveSaathi privacy policy",
        "from": "In force from {date}. DriveSaathi is made by {operator}.",
        "parts": [
            ("In short", [
                ("1", "Your vehicles, logs and reminders stay on your phone. DriveSaathi has no account and no ads, does not use the internet, and sends nothing to us."),
                ("2", "Your vehicles, logs and reminders stay on your phone, and we never receive them. DriveSaathi has no account and no ads. It sends us only two things: feedback you choose to write, and crash reports, which you can switch off."),
                ("3", "Your records stay on your phone, and in your own Google Drive if you turn that on. We never receive them. DriveSaathi has no account. We receive only the feedback you write, and crash reports and usage counts, which you can switch off. The free version shows ads from Google."),
            ]),
            ("What stays on your phone", [
                "Everything you enter: vehicle names and number plates, fuel, costs, services, odometer readings, notes, reminders and settings. The app keeps it in its own storage, which other apps cannot read.",
                "When you first open the app, it reads the country of your SIM card and network, your time zone and your phone’s language to suggest a currency and units. It does not read your phone number or location, and this never leaves the phone.",
            ]),
            ("Backup files you make", [
                "A backup file holds all your records, with number plates, costs and notes. It is not locked with a password, so anyone who has the file can read it. It goes only where you send it, such as WhatsApp or your files. We never receive it.",
            ]),
            ("Android’s own backup", [
                "If backup is switched on in your phone’s settings, Android may keep a copy of the app’s data in your own Google account, so it can come back on a new phone. Google runs this backup and we cannot see it. You can switch it off in your phone’s settings, under Google or Backup.",
            ]),
            ("Automatic backup to Google Drive", [
                ("3", "Only if you turn it on, the app saves a copy of all your records in your own Google Drive once a week, or sooner after many changes. It keeps the newest five copies in a hidden folder that only DriveSaathi can open. The app can open nothing else in your Drive."),
                ("3", "To show which account is used, the app reads your Google email address and keeps it on your phone. We never see the address or the copies. Google keeps them under its own policy."),
            ]),
            ("What the app sends", [
                ("1", "Nothing. This version has no permission to use the internet."),
                ("23", "Feedback, only when you press Send:"),
                ("23", [
                    "the type (idea, problem or partner) and the message you write",
                    "a phone number or email, only if you add one, so that we can reply",
                    "the app’s version and language, and the time",
                ]),
                ("23", "Crash reports, when the app fails, so that we can repair it:"),
                ("23", [
                    "the kind of error and the place in the app’s code where it happened",
                    "phone model, Android version, free memory and storage, screen direction, app version and time",
                    "random numbers made for this installation of the app. They do not say who you are",
                ]),
                ("23", "The app removes the wording of every error before it is sent, because that wording could hold something you typed. Reports never hold names, number plates, amounts or notes. You can switch crash reports off in Settings at any time."),
                ("23", "While crash reports are on, the app also asks Google at start-up how to send them. Google then sees the phone model, Android version, app version and the random number of this installation."),
                ("3", "Usage counts, so that we know what helps:"),
                ("3", [
                    "steps such as the first log, a second full tank, a week with a log, a new reminder or a backup. Never what you logged",
                    "when the app is opened and for how long, which ads were shown or tapped, and a purchase of Pro",
                    "phone model, Android version, app version, language, a rough location worked out from the internet address, and a random number for this installation",
                ]),
                ("3", "In the European Economic Area, the United Kingdom and Switzerland, usage counts are off until you switch them on. Elsewhere they are on until you switch them off in Settings. We do not use them for ads."),
                ("3", "Now and then the app asks Google for current fuel prices and app settings. Google then sees the app version, language, country, time zone and the random number of this installation, but nothing you entered."),
                ("3", "If you buy Pro, Google Play takes the payment. Google shows us the order, such as its number, date, amount and country. We never see your card."),
                ("23", "To keep out false messages, Google Play checks that feedback comes from the real app. Like every internet service, Google’s servers see your internet (IP) address during a connection. We do not see it."),
                "Google Play has its own policy. It may show us how many people installed the app and, if you share this with Google, general reports about crashes.",
            ]),
            ("Ads in the free version", [
                ("3", "Ads come from Google AdMob. For them, Google collects your phone’s advertising ID and internet address (which shows roughly where you are), what you do with the ads, and technical facts about the phone and app. Google uses this to choose, measure and protect ads, and shares it with its advertising partners. We never give Google your records for this."),
                ("3", "In the European Economic Area, the United Kingdom and Switzerland, a form asks you first. You can change your answer under Settings > Ad choices. Everywhere, you can reset or delete the advertising ID in your phone’s settings, under Google > Ads."),
                ("3", "With Pro there are no ads, and the app does not start the ad service. How Google uses this data: policies.google.com/technologies/partner-sites"),
            ]),
            ("Who receives it", [
                ("1", "Nobody. We receive no data, so we have none to share or sell."),
                ("2", "Only us, and Google, whose Firebase service stores it for us. Google’s computers may be in other countries. The connection is always encrypted. We never sell data or use it for advertising."),
                ("3", "We, and Google. Google’s Firebase service stores feedback, crash reports and usage counts for us; for ads, Google and its partners use the data described above themselves. Google’s computers may be in other countries. The connection is always encrypted. We never sell your data, and your records are never used for advertising."),
            ]),
            ("How long it is kept", [
                "Records on your phone stay until you delete them, clear the app’s storage or remove the app.",
                ("23", "Feedback is deleted after {months} months at the latest. Crash reports are deleted by Google after about 90 days."),
                ("3", "Google deletes usage counts that belong to a random number after 2 months; totals without a number stay. Copies in your Google Drive stay until you delete them."),
            ]),
            ("How to have data deleted", [
                "On your phone: delete a record in the app, or remove the app to delete everything. Backup files you saved elsewhere, and Android’s backup, must be deleted there.",
                ("23", "Feedback: write to {email} and say roughly when you sent it and what it was about, or which contact you gave. We delete it within 30 days. Crash reports do not say who you are, so we cannot find yours; they are deleted by themselves."),
                ("3", "Usage counts: switch them off in Settings. The app then drops its random number, so older counts can no longer be linked to your phone. Google Drive copies: Settings > Backup and restore > Turn off > Turn off and delete the copies."),
            ]),
            ("Children", ["DriveSaathi is made for drivers. It is not aimed at children."]),
            ("Changes", ["If the app starts to send anything else, we change this page first and update the date above."]),
            ("Contact", ["{operator}, {email}"]),
        ],
    },
    "ur": {
        "name": "اردو",
        "title": "ڈرائیو ساتھی (DriveSaathi) کی رازداری کی پالیسی",
        "from": "{date} سے نافذ۔ ڈرائیو ساتھی {operator} نے بنائی ہے۔",
        "parts": [
            ("مختصر بات", [
                ("1", "آپ کی گاڑیاں، اندراجات اور یاد دہانیاں آپ کے فون میں رہتی ہیں۔ ڈرائیو ساتھی میں نہ اکاؤنٹ ہے نہ اشتہار۔ یہ انٹرنیٹ استعمال نہیں کرتی اور ہمیں کچھ نہیں بھیجتی۔"),
                ("2", "آپ کی گاڑیاں، اندراجات اور یاد دہانیاں آپ کے فون میں رہتی ہیں اور ہمیں کبھی نہیں ملتیں۔ ڈرائیو ساتھی میں نہ اکاؤنٹ ہے نہ اشتہار۔ یہ ہمیں صرف دو چیزیں بھیجتی ہے: وہ رائے جو آپ خود لکھیں، اور خرابی کی رپورٹ، جسے آپ بند کر سکتے ہیں۔"),
                ("3", "آپ کا ریکارڈ آپ کے فون میں رہتا ہے، اور اگر آپ آن کریں تو آپ کی اپنی گوگل ڈرائیو میں بھی۔ یہ ہمیں کبھی نہیں ملتا۔ ڈرائیو ساتھی میں کوئی اکاؤنٹ نہیں۔ ہمیں صرف آپ کی لکھی ہوئی رائے، خرابی کی رپورٹ اور استعمال کی گنتی ملتی ہے؛ آخری دونوں آپ بند کر سکتے ہیں۔ مفت ورژن میں گوگل کے اشتہار آتے ہیں۔"),
            ]),
            ("کیا آپ کے فون میں رہتا ہے", [
                "جو کچھ آپ درج کرتے ہیں: گاڑیوں کے نام اور نمبر پلیٹ، ایندھن، اخراجات، سروس، میٹر ریڈنگ، نوٹ، یاد دہانیاں اور ترتیبات۔ ایپ یہ سب اپنی جگہ محفوظ رکھتی ہے جسے دوسری ایپس نہیں پڑھ سکتیں۔",
                "پہلی بار کھلنے پر ایپ آپ کی سم اور نیٹ ورک کا ملک، ٹائم زون اور فون کی زبان دیکھتی ہے تاکہ کرنسی اور اکائیاں تجویز کر سکے۔ یہ آپ کا فون نمبر یا مقام نہیں پڑھتی، اور یہ معلومات فون سے باہر نہیں جاتیں۔",
            ]),
            ("بیک اپ فائل جو آپ بناتے ہیں", [
                "بیک اپ فائل میں آپ کا سارا ریکارڈ ہوتا ہے، نمبر پلیٹ، اخراجات اور نوٹ سمیت۔ اس پر پاس ورڈ نہیں ہوتا، اس لیے یہ فائل جس کے پاس ہو وہ اسے پڑھ سکتا ہے۔ یہ صرف وہیں جاتی ہے جہاں آپ بھیجیں، جیسے واٹس ایپ یا آپ کی فائلیں۔ یہ ہمیں کبھی نہیں ملتی۔",
            ]),
            ("اینڈرائیڈ کا اپنا بیک اپ", [
                "اگر آپ کے فون کی ترتیبات میں بیک اپ آن ہے تو اینڈرائیڈ ایپ کے ڈیٹا کی ایک نقل آپ کے اپنے گوگل اکاؤنٹ میں رکھ سکتا ہے تاکہ نئے فون پر واپس آ سکے۔ یہ بیک اپ گوگل چلاتا ہے اور ہم اسے نہیں دیکھ سکتے۔ آپ اسے فون کی ترتیبات میں Google یا Backup کے تحت بند کر سکتے ہیں۔",
            ]),
            ("گوگل ڈرائیو میں خودکار بیک اپ", [
                ("3", "صرف اگر آپ اسے آن کریں تو ایپ ہفتے میں ایک بار، یا زیادہ تبدیلیوں پر اس سے پہلے، آپ کے سارے ریکارڈ کی ایک کاپی آپ کی اپنی گوگل ڈرائیو میں رکھتی ہے۔ تازہ ترین پانچ کاپیاں ایک چھپے ہوئے فولڈر میں رہتی ہیں جسے صرف ڈرائیو ساتھی کھول سکتی ہے۔ ایپ آپ کی ڈرائیو میں اور کچھ نہیں کھول سکتی۔"),
                ("3", "یہ دکھانے کے لیے کہ کون سا اکاؤنٹ استعمال ہو رہا ہے، ایپ آپ کا گوگل ای میل پتہ پڑھتی ہے اور اسے آپ کے فون میں رکھتی ہے۔ ہم نہ یہ پتہ دیکھتے ہیں نہ کاپیاں۔ گوگل انہیں اپنی پالیسی کے مطابق رکھتا ہے۔"),
            ]),
            ("ایپ کیا بھیجتی ہے", [
                ("1", "کچھ نہیں۔ اس ورژن کے پاس انٹرنیٹ استعمال کرنے کی اجازت ہی نہیں۔"),
                ("23", "آپ کی رائے، صرف جب آپ ”بھیجیں“ دبائیں:"),
                ("23", [
                    "قسم (تجویز، مسئلہ یا ساتھ کام) اور آپ کا لکھا ہوا پیغام",
                    "فون نمبر یا ای میل، صرف اگر آپ جواب کے لیے خود لکھیں",
                    "ایپ کا ورژن اور زبان، اور وقت",
                ]),
                ("23", "خرابی کی رپورٹ، جب ایپ رک جائے، تاکہ ہم اسے ٹھیک کر سکیں:"),
                ("23", [
                    "خرابی کی قسم اور ایپ کے کوڈ میں اس کی جگہ",
                    "فون کا ماڈل، اینڈرائیڈ کا ورژن، خالی میموری اور اسٹوریج، اسکرین کا رخ، ایپ کا ورژن اور وقت",
                    "ایپ کی اس تنصیب کے لیے بنائے گئے بے ترتیب نمبر، جو یہ نہیں بتاتے کہ آپ کون ہیں",
                ]),
                ("23", "بھیجنے سے پہلے ایپ ہر خرابی کی عبارت نکال دیتی ہے، کیونکہ اس میں آپ کی لکھی ہوئی کوئی چیز ہو سکتی ہے۔ رپورٹ میں نام، نمبر پلیٹ، رقم یا نوٹ کبھی نہیں ہوتے۔ آپ ترتیبات میں خرابی کی رپورٹ کسی بھی وقت بند کر سکتے ہیں۔"),
                ("23", "جب خرابی کی رپورٹ آن ہو تو ایپ کھلتے وقت گوگل سے یہ بھی پوچھتی ہے کہ رپورٹ کیسے بھیجنی ہے۔ اس وقت گوگل فون کا ماڈل، اینڈرائیڈ کا ورژن، ایپ کا ورژن اور اس تنصیب کا بے ترتیب نمبر دیکھتا ہے۔"),
                ("3", "استعمال کی گنتی، تاکہ ہمیں پتہ چلے کہ کیا کام آ رہا ہے:"),
                ("3", [
                    "پہلا اندراج، دوسرا فل ٹینک، اندراج والا ہفتہ، نئی یاد دہانی یا بیک اپ جیسے کام۔ یہ کبھی نہیں کہ آپ نے کیا درج کیا",
                    "ایپ کب اور کتنی دیر کھلی رہی، کون سے اشتہار دکھائے یا دبائے گئے، اور پرو کی خریداری",
                    "فون کا ماڈل، اینڈرائیڈ کا ورژن، ایپ کا ورژن، زبان، انٹرنیٹ پتے سے اندازاً علاقہ، اور اس تنصیب کا بے ترتیب نمبر",
                ]),
                ("3", "یورپی اقتصادی علاقے (EEA)، برطانیہ اور سوئٹزرلینڈ میں استعمال کی گنتی تب تک بند رہتی ہے جب تک آپ اسے آن نہ کریں۔ باقی جگہوں پر یہ آن ہوتی ہے اور آپ ترتیبات میں اسے بند کر سکتے ہیں۔ ہم اسے اشتہارات کے لیے استعمال نہیں کرتے۔"),
                ("3", "کبھی کبھی ایپ گوگل سے ایندھن کی موجودہ قیمتیں اور ایپ کی ترتیبات پوچھتی ہے۔ اس وقت گوگل ایپ کا ورژن، زبان، ملک، ٹائم زون اور اس تنصیب کا بے ترتیب نمبر دیکھتا ہے، لیکن آپ کی درج کی ہوئی کوئی چیز نہیں۔"),
                ("3", "اگر آپ پرو خریدیں تو ادائیگی گوگل پلے لیتا ہے۔ گوگل ہمیں آرڈر دکھاتا ہے، جیسے اس کا نمبر، تاریخ، رقم اور ملک۔ ہم آپ کا کارڈ کبھی نہیں دیکھتے۔"),
                ("23", "جعلی پیغامات روکنے کے لیے گوگل پلے جانچتا ہے کہ رائے اصل ایپ سے آئی ہے۔ ہر انٹرنیٹ سروس کی طرح، رابطے کے دوران گوگل کے سرور آپ کا انٹرنیٹ (IP) پتہ دیکھتے ہیں۔ ہم اسے نہیں دیکھتے۔"),
                "گوگل پلے کی اپنی پالیسی ہے۔ وہ ہمیں بتا سکتا ہے کہ کتنے لوگوں نے ایپ انسٹال کی، اور اگر آپ گوگل کو اجازت دیں تو خرابیوں کی عمومی رپورٹ بھی۔",
            ]),
            ("مفت ورژن میں اشتہار", [
                ("3", "اشتہار گوگل کی AdMob سروس سے آتے ہیں۔ ان کے لیے گوگل آپ کے فون کی اشتہاری آئی ڈی اور انٹرنیٹ پتہ (جس سے اندازاً آپ کا علاقہ پتہ چلتا ہے)، اشتہار کے ساتھ آپ کیا کرتے ہیں، اور فون اور ایپ کی تکنیکی معلومات لیتا ہے۔ گوگل اس سے اشتہار چنتا، ناپتا اور محفوظ رکھتا ہے اور اسے اپنے اشتہاری ساتھیوں کو بھی دیتا ہے۔ ہم اس کے لیے گوگل کو آپ کا ریکارڈ کبھی نہیں دیتے۔"),
                ("3", "یورپی اقتصادی علاقے (EEA)، برطانیہ اور سوئٹزرلینڈ میں پہلے ایک فارم آپ سے پوچھتا ہے۔ آپ اپنا جواب ترتیبات > اشتہارات کی ترجیحات میں بدل سکتے ہیں۔ ہر جگہ آپ فون کی ترتیبات میں Google > Ads کے تحت اشتہاری آئی ڈی بدل یا حذف کر سکتے ہیں۔"),
                ("3", "پرو میں کوئی اشتہار نہیں، اور ایپ اشتہار کی سروس شروع ہی نہیں کرتی۔ گوگل یہ معلومات کیسے استعمال کرتا ہے: policies.google.com/technologies/partner-sites"),
            ]),
            ("یہ کس کو ملتا ہے", [
                ("1", "کسی کو نہیں۔ ہمیں کوئی ڈیٹا نہیں ملتا، اس لیے ہمارے پاس دینے یا بیچنے کو کچھ نہیں۔"),
                ("2", "صرف ہمیں، اور گوگل کو، جس کی Firebase سروس اسے ہمارے لیے محفوظ رکھتی ہے۔ گوگل کے کمپیوٹر دوسرے ملکوں میں ہو سکتے ہیں۔ رابطہ ہمیشہ خفیہ (encrypted) ہوتا ہے۔ ہم ڈیٹا نہ بیچتے ہیں نہ اشتہارات کے لیے استعمال کرتے ہیں۔"),
                ("3", "ہمیں، اور گوگل کو۔ گوگل کی Firebase سروس رائے، خرابی کی رپورٹ اور استعمال کی گنتی ہمارے لیے محفوظ رکھتی ہے؛ اشتہارات کے لیے گوگل اور اس کے ساتھی اوپر بتائی گئی معلومات خود استعمال کرتے ہیں۔ گوگل کے کمپیوٹر دوسرے ملکوں میں ہو سکتے ہیں۔ رابطہ ہمیشہ خفیہ (encrypted) ہوتا ہے۔ ہم آپ کا ڈیٹا کبھی نہیں بیچتے، اور آپ کا ریکارڈ کبھی اشتہارات کے لیے استعمال نہیں ہوتا۔"),
            ]),
            ("کب تک رکھا جاتا ہے", [
                "آپ کے فون کا ریکارڈ تب تک رہتا ہے جب تک آپ اسے حذف نہ کریں، ایپ کی اسٹوریج صاف نہ کریں یا ایپ نہ ہٹائیں۔",
                ("23", "رائے زیادہ سے زیادہ {months} مہینوں بعد حذف کر دی جاتی ہے۔ خرابی کی رپورٹیں گوگل تقریباً 90 دن بعد حذف کر دیتا ہے۔"),
                ("3", "بے ترتیب نمبر سے جڑی استعمال کی گنتی گوگل 2 مہینے بعد حذف کر دیتا ہے؛ نمبر کے بغیر کل تعداد باقی رہتی ہے۔ آپ کی گوگل ڈرائیو کی کاپیاں تب تک رہتی ہیں جب تک آپ انہیں حذف نہ کریں۔"),
            ]),
            ("ڈیٹا کیسے حذف کروائیں", [
                "آپ کے فون پر: ایپ میں اندراج حذف کریں، یا سب کچھ مٹانے کے لیے ایپ ہٹا دیں۔ جو بیک اپ فائلیں آپ نے کہیں اور رکھی ہیں، اور اینڈرائیڈ کا بیک اپ، وہیں سے حذف کرنا ہوں گے۔",
                ("23", "رائے: {email} پر لکھیں اور بتائیں کہ تقریباً کب بھیجی تھی اور کس بارے میں تھی، یا کون سا رابطہ دیا تھا۔ ہم اسے 30 دن کے اندر حذف کر دیں گے۔ خرابی کی رپورٹ یہ نہیں بتاتی کہ آپ کون ہیں، اس لیے ہم آپ کی رپورٹ ڈھونڈ نہیں سکتے؛ وہ خود ہی حذف ہو جاتی ہیں۔"),
                ("3", "استعمال کی گنتی: اسے ترتیبات میں بند کر دیں۔ ایپ پھر اپنا بے ترتیب نمبر چھوڑ دیتی ہے، اس لیے پرانی گنتی آپ کے فون سے نہیں جوڑی جا سکتی۔ گوگل ڈرائیو کی کاپیاں: ترتیبات > بیک اپ اور بحالی > بند کریں > بند کریں اور کاپیاں حذف کریں۔"),
            ]),
            ("بچے", ["ڈرائیو ساتھی گاڑی چلانے والوں کے لیے ہے، بچوں کے لیے نہیں۔"]),
            ("تبدیلیاں", ["اگر ایپ کچھ اور بھیجنا شروع کرے تو ہم پہلے یہ صفحہ بدلیں گے اور اوپر کی تاریخ نئی کریں گے۔"]),
            ("رابطہ", ["{operator}، {email}"]),
        ],
    },
    "ar": {
        "name": "العربية",
        "title": "سياسة الخصوصية لتطبيق DriveSaathi",
        "from": "سارية من {date}. تطبيق DriveSaathi من إعداد {operator}.",
        "parts": [
            ("باختصار", [
                ("1", "تبقى مركباتك وسجلاتك وتذكيراتك على هاتفك. لا يحتاج DriveSaathi إلى حساب ولا يعرض إعلانات، ولا يستخدم الإنترنت، ولا يرسل إلينا أي شيء."),
                ("2", "تبقى مركباتك وسجلاتك وتذكيراتك على هاتفك ولا تصل إلينا أبدًا. لا يحتاج DriveSaathi إلى حساب ولا يعرض إعلانات. ولا يرسل إلينا إلا شيئين: الملاحظات التي تختار كتابتها، وتقارير الأعطال التي يمكنك إيقافها."),
                ("3", "تبقى سجلاتك على هاتفك، وفي Google Drive الخاص بك إذا فعّلت ذلك، ولا تصل إلينا أبدًا. لا يحتاج DriveSaathi إلى حساب. لا يصلنا إلا ما تكتبه من ملاحظات، وتقارير الأعطال وأعداد الاستخدام التي يمكنك إيقافها. وتعرض النسخة المجانية إعلانات من Google."),
            ]),
            ("ما يبقى على هاتفك", [
                "كل ما تُدخله: أسماء المركبات وأرقام اللوحات، والوقود، والتكاليف، والصيانة، وقراءات العداد، والملاحظات، والتذكيرات، والإعدادات. يحفظها التطبيق في مساحته الخاصة التي لا تستطيع التطبيقات الأخرى قراءتها.",
                "عند فتح التطبيق أول مرة، يقرأ بلد شريحة الاتصال والشبكة والمنطقة الزمنية ولغة الهاتف ليقترح العملة والوحدات. لا يقرأ رقم هاتفك ولا موقعك، ولا تغادر هذه المعلومات الهاتف.",
            ]),
            ("ملفات النسخ الاحتياطي التي تنشئها", [
                "يحتوي ملف النسخة الاحتياطية على كل سجلاتك، بما فيها أرقام اللوحات والتكاليف والملاحظات. وهو غير محمي بكلمة مرور، فكل من لديه الملف يمكنه قراءته. لا يذهب إلا إلى حيث ترسله، مثل واتساب أو ملفاتك. ولا يصل إلينا أبدًا.",
            ]),
            ("النسخ الاحتياطي من أندرويد", [
                "إذا كان النسخ الاحتياطي مفعّلًا في إعدادات هاتفك، فقد يحتفظ أندرويد بنسخة من بيانات التطبيق في حسابك أنت على Google كي تعود على هاتف جديد. تدير Google هذه النسخة ولا يمكننا رؤيتها. يمكنك إيقافها من إعدادات الهاتف ضمن Google أو النسخ الاحتياطي.",
            ]),
            ("النسخ الاحتياطي التلقائي إلى Google Drive", [
                ("3", "فقط إذا فعّلته، يحفظ التطبيق نسخة من كل سجلاتك في Google Drive الخاص بك مرة كل أسبوع، أو قبل ذلك بعد تغييرات كثيرة. ويحتفظ بأحدث خمس نسخ في مجلد مخفي لا يفتحه إلا DriveSaathi. ولا يستطيع التطبيق فتح أي شيء آخر في Drive."),
                ("3", "ليعرض لك الحساب المستخدم، يقرأ التطبيق عنوان بريدك في Google ويحفظه على هاتفك. لا نرى العنوان ولا النسخ. وتحتفظ بها Google وفق سياستها."),
            ]),
            ("ما يرسله التطبيق", [
                ("1", "لا شيء. ليس لدى هذا الإصدار إذن لاستخدام الإنترنت."),
                ("23", "الملاحظات، فقط عندما تضغط «إرسال»:"),
                ("23", [
                    "النوع (فكرة أو مشكلة أو شراكة) والرسالة التي تكتبها",
                    "رقم هاتف أو بريد إلكتروني، فقط إذا أضفته كي نرد عليك",
                    "إصدار التطبيق ولغته، والوقت",
                ]),
                ("23", "تقارير الأعطال، عندما يتعطل التطبيق، كي نصلحه:"),
                ("23", [
                    "نوع الخطأ ومكان حدوثه في شيفرة التطبيق",
                    "طراز الهاتف وإصدار أندرويد والذاكرة والمساحة المتاحتان واتجاه الشاشة وإصدار التطبيق والوقت",
                    "أرقام عشوائية خاصة بهذا التثبيت، ولا تدل على هويتك",
                ]),
                ("23", "يحذف التطبيق نص كل خطأ قبل إرساله، لأنه قد يحتوي على شيء كتبته. لا تحتوي التقارير أبدًا على أسماء أو أرقام لوحات أو مبالغ أو ملاحظات. يمكنك إيقاف تقارير الأعطال من الإعدادات في أي وقت."),
                ("23", "عندما تكون تقارير الأعطال مفعّلة، يسأل التطبيق Google عند فتحه عن طريقة إرسالها. ترى Google حينها طراز الهاتف وإصدار Android وإصدار التطبيق والرقم العشوائي لهذا التثبيت."),
                ("3", "أعداد الاستخدام، كي نعرف ما يفيد:"),
                ("3", [
                    "خطوات مثل أول سجل، أو ثاني تعبئة كاملة، أو أسبوع فيه سجل، أو تذكير جديد، أو نسخة احتياطية. ولا تشمل أبدًا ما سجلته",
                    "متى يُفتح التطبيق وكم يبقى مفتوحًا، وأي إعلانات عُرضت أو ضُغطت، وشراء Pro",
                    "طراز الهاتف وإصدار أندرويد وإصدار التطبيق واللغة وموقع تقريبي مستنتج من عنوان الإنترنت ورقم عشوائي لهذا التثبيت",
                ]),
                ("3", "في المنطقة الاقتصادية الأوروبية والمملكة المتحدة وسويسرا، تكون أعداد الاستخدام متوقفة حتى تفعّلها. وفي غيرها تكون مفعّلة حتى توقفها من الإعدادات. لا نستخدمها للإعلانات."),
                ("3", "يسأل التطبيق Google من حين لآخر عن أسعار الوقود الحالية وإعدادات التطبيق. ترى Google حينها إصدار التطبيق واللغة والبلد والمنطقة الزمنية والرقم العشوائي لهذا التثبيت، ولا ترى شيئًا مما أدخلته."),
                ("3", "إذا اشتريت Pro، يتولى Google Play الدفع. وتعرض لنا Google الطلب، مثل رقمه وتاريخه ومبلغه وبلده. ولا نرى بطاقتك أبدًا."),
                ("23", "لمنع الرسائل المزيفة، يتحقق Google Play من أن الملاحظات تأتي من التطبيق الأصلي. وكأي خدمة على الإنترنت، ترى خوادم Google عنوان الإنترنت (IP) الخاص بك أثناء الاتصال. نحن لا نراه."),
                "لمتجر Google Play سياسته الخاصة. قد يعرض لنا عدد من ثبّتوا التطبيق، وتقارير عامة عن الأعطال إذا وافقت على مشاركتها مع Google.",
            ]),
            ("الإعلانات في النسخة المجانية", [
                ("3", "تأتي الإعلانات من خدمة AdMob من Google. ولأجلها تجمع Google معرّف الإعلانات في هاتفك وعنوان الإنترنت (الذي يدل على موقعك التقريبي) وتفاعلك مع الإعلانات ومعلومات تقنية عن الهاتف والتطبيق. تستخدم Google ذلك لاختيار الإعلانات وقياسها وحمايتها، وتشاركه مع شركائها الإعلانيين. ولا نعطي Google سجلاتك لهذا الغرض أبدًا."),
                ("3", "في المنطقة الاقتصادية الأوروبية والمملكة المتحدة وسويسرا، يسألك نموذج أولًا. ويمكنك تغيير إجابتك من الإعدادات > خيارات الإعلانات. وفي كل مكان، يمكنك إعادة تعيين معرّف الإعلانات أو حذفه من إعدادات الهاتف ضمن Google > الإعلانات."),
                ("3", "مع Pro لا توجد إعلانات، ولا يشغّل التطبيق خدمة الإعلانات. كيف تستخدم Google هذه البيانات: policies.google.com/technologies/partner-sites"),
            ]),
            ("من يتلقى البيانات", [
                ("1", "لا أحد. لا نتلقى أي بيانات، فليس لدينا ما نشاركه أو نبيعه."),
                ("2", "نحن فقط، وGoogle التي تحفظها لنا خدمتها Firebase. قد تكون حواسيب Google في بلدان أخرى. الاتصال مشفّر دائمًا. لا نبيع البيانات أبدًا ولا نستخدمها للإعلانات."),
                ("3", "نحن وGoogle. تحفظ لنا خدمة Firebase من Google الملاحظات وتقارير الأعطال وأعداد الاستخدام؛ أما في الإعلانات، فتستخدم Google وشركاؤها البيانات المذكورة أعلاه بأنفسهم. قد تكون حواسيب Google في بلدان أخرى. الاتصال مشفّر دائمًا. لا نبيع بياناتك أبدًا، ولا تُستخدم سجلاتك للإعلانات أبدًا."),
            ]),
            ("مدة الاحتفاظ", [
                "تبقى السجلات على هاتفك حتى تحذفها أو تمسح مساحة تخزين التطبيق أو تزيل التطبيق.",
                ("23", "تُحذف الملاحظات بعد {months} شهرًا على الأكثر. وتحذف Google تقارير الأعطال بعد نحو 90 يومًا."),
                ("3", "تحذف Google أعداد الاستخدام المرتبطة برقم عشوائي بعد شهرين، وتبقى المجاميع التي لا تحمل رقمًا. وتبقى النسخ في Google Drive حتى تحذفها."),
            ]),
            ("كيف تطلب حذف البيانات", [
                "على هاتفك: احذف السجل في التطبيق، أو أزل التطبيق لحذف كل شيء. أما ملفات النسخ الاحتياطي التي حفظتها في مكان آخر ونسخة أندرويد فيجب حذفها من هناك.",
                ("23", "الملاحظات: اكتب إلى {email} واذكر متى أرسلتها تقريبًا وموضوعها، أو وسيلة الاتصال التي كتبتها. نحذفها خلال 30 يومًا. لا تدل تقارير الأعطال على هويتك، فلا يمكننا العثور على تقاريرك، وهي تُحذف تلقائيًا."),
                ("3", "أعداد الاستخدام: أوقفها من الإعدادات. يتخلى التطبيق عندها عن رقمه العشوائي، فلا يمكن ربط الأعداد القديمة بهاتفك. نسخ Google Drive: الإعدادات > النسخ الاحتياطي والاستعادة > إيقاف > إيقاف وحذف النسخ."),
            ]),
            ("الأطفال", ["تطبيق DriveSaathi مخصص للسائقين، وليس موجهًا إلى الأطفال."]),
            ("التغييرات", ["إذا بدأ التطبيق بإرسال أي شيء آخر، نغيّر هذه الصفحة أولًا ونحدّث التاريخ أعلاه."]),
            ("التواصل", ["{operator}، {email}"]),
        ],
    },
}

STYLE = """
:root{--bg:#F3F7F6;--card:#fff;--text:#0B1F1E;--soft:#4A5E5B;--brand:#0F766E}
@media(prefers-color-scheme:dark){:root{--bg:#0A1113;--card:#121C1F;--text:#E7F0EF;--soft:#9DB2AF;--brand:#2DD4BF}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font:17px/1.6 system-ui,sans-serif}
main{max-width:720px;margin:auto;padding:24px 16px 64px}
nav{display:flex;gap:20px;flex-wrap:wrap}
a{color:var(--brand)}
article{background:var(--card);border-radius:24px;padding:24px;margin-top:24px}
article[dir=rtl]{line-height:1.9}
h1{font-size:1.6em;line-height:1.4;margin:0 0 8px}
h2{font-size:1.15em;margin:28px 0 4px}
p{margin:8px 0}li{margin:4px 0}
.from{color:var(--soft)}
mark{background:#FDE047;color:#000;padding:0 4px;border-radius:4px}
""".strip()


def fill(text):
    # The texts are ours and hold no HTML; only the facts do.
    return re.sub(r"\{(\w+)\}", lambda m: FACTS[m[1]], html.escape(text, quote=False))


def article(language, build):
    t = TEXT[language]
    direction = "ltr" if language == "en" else "rtl"
    out = [
        f'<article id="{language}" lang="{language}" dir="{direction}">',
        f'<h1>{fill(t["title"])}</h1>',
        f'<p class="from">{fill(t["from"])}</p>',
    ]
    for heading, body in t["parts"]:
        kept = [
            item[1] if isinstance(item, tuple) else item
            for item in body
            if not isinstance(item, tuple) or build in item[0]
        ]
        if kept:
            out.append(f"<h2>{fill(heading)}</h2>")
        for item in kept:
            if isinstance(item, list):
                rows = "".join(f"<li>{fill(row)}</li>" for row in item)
                out.append(f"<ul>{rows}</ul>")
            else:
                out.append(f"<p>{fill(item)}</p>")
    return "\n".join(out + ["</article>"])


for build in "123":
    links = "".join(
        f'<a href="#{language}" lang="{language}">{t["name"]}</a>'
        for language, t in TEXT.items()
    )
    page = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>DriveSaathi privacy policy</title>
<style>
{STYLE}
</style>
</head>
<body>
<main>
<nav>{links}</nav>
{chr(10).join(article(language, build) for language in TEXT)}
</main>
</body>
</html>
"""
    target = HERE / f"build-{build}" / "index.html"
    target.parent.mkdir(exist_ok=True)
    target.write_text(page)
    print(f"{target.relative_to(ROOT)}: {page.count('<mark>')} marked places")
