#!/usr/bin/env python3
"""Makes the store page pictures in English, Urdu and Arabic.

    python3 store/listing/make_pictures.py

Runs the app's own screens with invented sample data
(test/store/store_screens.dart), then adds a line of text above each. Also
draws the 1024 x 500 banner and checks the length of every store text.
Needs Google Chrome.
"""
import base64
import pathlib
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
LIMITS = {
    "title": 30, "short_description": 80,
    "full_description": 4000, "full_description_complete": 4000,
}

WORDS = {
    "en-US": ("en", "ltr", "DriveSaathi", "Fuel, costs and reminders for your car and bike", [
        ("1_home", "See what your vehicle really costs"),
        ("2_fuel", "Log a fill-up in seconds"),
        ("3_reports", "Costs and mileage, clearly shown"),
        ("4_reminders", "Reminders for oil, service and tax"),
        ("5_history", "Every fill-up and cost in one place"),
        ("6_backup", "Save everything to one backup file"),
        ("7_drive", "Automatic backup to your Google Drive"),
    ]),
    "ur": ("ur", "rtl", "ڈرائیو ساتھی", "کار اور بائیک کا ایندھن، خرچ اور یاد دہانیاں", [
        ("1_home", "گاڑی پر اصل خرچ دیکھیں"),
        ("2_fuel", "چند سیکنڈ میں ایندھن درج کریں"),
        ("3_reports", "خرچ اور مائلیج، صاف نظر میں"),
        ("4_reminders", "آئل، سروس اور ٹیکس کی یاد دہانی"),
        ("5_history", "ہر اندراج ایک ہی جگہ"),
        ("6_backup", "سارا ریکارڈ ایک بیک اپ فائل میں"),
        ("7_drive", "گوگل ڈرائیو میں خودکار بیک اپ"),
    ]),
    "ar": ("ar", "rtl", "DriveSaathi", "الوقود والمصاريف والتذكيرات لسيارتك ودراجتك", [
        ("1_home", "اعرف كم تكلفك مركبتك فعلًا"),
        ("2_fuel", "سجّل التعبئة في ثوانٍ"),
        ("3_reports", "المصاريف والاستهلاك بوضوح"),
        ("4_reminders", "تذكيرات بالزيت والصيانة والرسوم"),
        ("5_history", "كل سجلاتك في مكان واحد"),
        ("6_backup", "احفظ كل شيء في ملف واحد"),
        ("7_drive", "نسخ تلقائي إلى Google Drive"),
    ]),
}


def data(path, kind):
    return f"data:{kind};base64," + base64.b64encode(path.read_bytes()).decode()


FONTS = "".join(
    f"@font-face{{font-family:{name};src:url({data(ROOT / 'assets/fonts' / file, 'font/ttf')});"
    "font-weight:100 900}"
    for name, file in [
        ("Inter", "Inter-Variable.ttf"),
        ("Naskh", "NotoNaskhArabic-Variable.ttf"),
        ("Nastaliq", "NotoNastaliqUrdu-Variable.ttf"),
    ]
)
STYLE = FONTS + """
*{box-sizing:border-box;margin:0}
body{color:#fff}
.sheet{display:flex}
.shot{width:1080px;height:1920px;flex:none;overflow:hidden;text-align:center;
 background:linear-gradient(160deg,#0F766E,#134E4A)}
.shot h1{height:290px;display:flex;align-items:center;justify-content:center;
 padding:0 60px;font-weight:700;font-size:62px;line-height:1.25;text-wrap:balance}
.shot img{display:block;margin:auto;width:848px;border-radius:56px;
 border:10px solid #0B1F1E;box-shadow:0 24px 60px #0006}
.banner{width:1024px;height:500px;display:flex;align-items:center;gap:56px;
 padding:0 72px;background:linear-gradient(120deg,#0F766E,#134E4A);overflow:hidden}
.banner svg{width:250px;height:250px;flex:none}
.banner h1{font-size:84px;line-height:1.2;font-weight:800}
.banner p{text-wrap:balance;font-size:36px;line-height:1.5;margin-top:12px;color:#CCFBF1}
.ur h1{font-family:Inter,Nastaliq;line-height:2}
.en{font-family:Inter}.ur{font-family:Inter,Naskh}.ar{font-family:Inter,Naskh}
.ar h1{line-height:1.5}
"""


def draw(html, width, height, target_size=None):
    with tempfile.TemporaryDirectory() as temp:
        page, picture = pathlib.Path(temp, "p.html"), pathlib.Path(temp, "p.png")
        page.write_text(f"<!doctype html><meta charset=utf-8><style>{STYLE}</style>{html}")
        subprocess.run(
            [CHROME, "--headless=new", f"--user-data-dir={temp}/profile",
             "--hide-scrollbars", "--force-device-scale-factor=1",
             "--virtual-time-budget=4000", f"--window-size={width},{max(height, 600)}",
             f"--screenshot={picture}", page.as_uri()],
            check=True, capture_output=True,
        )
        # Google wants pictures without see-through parts.
        return Image.open(picture).convert("RGB").crop((0, 0, width, height))


def pictures(locale):
    language, direction, name, slogan, shots = WORDS[locale]
    folder = HERE / locale
    sheet = "".join(
        f'<div class="shot {language}" dir="{direction}"><h1>{text}</h1>'
        f'<img src="{data(ROOT / f"build/store/{language}_{shot}.png", "image/png")}"></div>'
        for shot, text in shots
    )
    whole = draw(f'<div class="sheet">{sheet}</div>', 1080 * len(shots), 1920)
    for i, (shot, _) in enumerate(shots):
        whole.crop((1080 * i, 0, 1080 * (i + 1), 1920)).save(
            folder / f"phone_{shot}.png", optimize=True
        )
    # The gauge alone: the banner is the icon's background.
    icon = (ROOT / "store/icon/icon.svg").read_text().replace(
        '<rect width="108" height="108" fill="url(#g)"/>', ""
    ).replace('viewBox="18 18 72 72"', 'viewBox="26 26 56 56"')
    draw(
        f'<div class="banner {language}" dir="{direction}">{icon}'
        f"<div><h1>{name}</h1><p>{slogan}</p></div></div>", 1024, 500,
    ).save(folder / "banner.png", optimize=True)


def main():
    long = []
    for locale in WORDS:
        for text, limit in LIMITS.items():
            length = len((HERE / locale / f"{text}.txt").read_text().strip())
            print(f"{locale:6} {text:18} {length:5} of {limit}")
            if length > limit:
                long.append(f"{locale}/{text}")
    if long:
        raise SystemExit(f"Too long: {', '.join(long)}")
    subprocess.run(
        ["flutter", "test", "--timeout", "20s", "--update-goldens",
         "test/store/store_screens.dart"], cwd=ROOT, check=True, capture_output=True,
    )
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(pictures, WORDS))


main()
