#!/usr/bin/env python3
"""Draws every DriveSaathi icon from one gauge, so they can never drift apart.

    python3 store/icon/make_icons.py

Writes the Android icons and start-screen mark under android/, and the
512 px store icon and the SVG next to this file. Pictures are drawn by Google
Chrome without a window; everything else needs only Python.

The drawing is on Android's 108-unit icon canvas: launchers cut it to a circle
or square, and always show the middle 66 units.
"""
import math
import pathlib
import subprocess
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
APP = HERE.parent.parent / "android/app/src"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

CX, CY, R = 54, 57, 24


def point(radius, angle):
    a = math.radians(angle)
    return f"{CX + radius * math.cos(a):.2f},{CY + radius * math.sin(a):.2f}"


def arc(start, end):
    large = 1 if end - start > 180 else 0
    return f"M{point(R, start)}A{R},{R} 0 {large} 1 {point(R, end)}"


# (path, stroke width, role, opacity)
GAUGE = [
    (arc(150, 390), 7, "dial", 0.35),
    (arc(150, 300), 7, "dial", 1),
    (f"M{CX},{CY}L{point(16, -48)}", 6, "needle", 1),
    (f"M{CX},{CY}h0.01", 11, "needle", 1),
]
# The test app: another colour, and a bar for themed icons, which have none.
DEV_BAR = [("M45,76h18", 5, "needle", 1)]

STORE = dict(top="#0F766E", bottom="#134E4A", dial="#FFFFFF", needle="#2DD4BF")
DEV = dict(top="#D97706", bottom="#7C2D12", dial="#FFFFFF", needle="#FDE68A")
NOTE = "<!-- Made by store/icon/make_icons.py; change it there. -->\n"


def vector(parts, colours, size=108):
    out = [
        NOTE + '<vector xmlns:android="http://schemas.android.com/apk/res/android"',
        f'    android:width="{size}dp"\n    android:height="{size}dp"',
        '    android:viewportWidth="108"\n    android:viewportHeight="108">',
    ]
    for path, width, role, opacity in parts:
        out.append(
            f'    <path\n        android:pathData="{path}"\n'
            f'        android:strokeColor="{colours[role]}"\n'
            f'        android:strokeAlpha="{opacity}"\n'
            f'        android:strokeWidth="{width}"\n'
            '        android:strokeLineCap="round"/>'
        )
    return "\n".join(out) + "\n</vector>\n"


def background(c):
    return (
        NOTE + '<shape xmlns:android="http://schemas.android.com/apk/res/android">\n'
        f'    <gradient android:angle="315" android:startColor="{c["top"]}"'
        f' android:endColor="{c["bottom"]}"/>\n</shape>\n'
    )


ADAPTIVE = NOTE + """<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>
</adaptive-icon>
"""


def svg(parts, c, view="18 18 72 72", clip="", size="100%"):
    shapes = {
        "": '<rect width="108" height="108" fill="url(#g)"/>',
        # Room around the shape, as old launchers expect.
        "round": '<circle cx="54" cy="54" r="36" fill="url(#g)"/>',
        "square": '<rect x="19" y="19" width="70" height="70" rx="15" fill="url(#g)"/>',
    }
    lines = "".join(
        f'<path d="{p}" fill="none" stroke="{c[r]}" stroke-opacity="{o}"'
        f' stroke-width="{w}" stroke-linecap="round"/>'
        for p, w, r, o in parts
    )
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view}" width="{size}"'
        f' height="{size}"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">'
        f'<stop offset="0" stop-color="{c["top"]}"/><stop offset="1" stop-color='
        f'"{c["bottom"]}"/></linearGradient></defs>{shapes[clip]}{lines}</svg>'
    )


def pictures(jobs):
    """Draws every (svg, pixels, file) on one page, then cuts them apart."""
    from PIL import Image

    x, places, tags = 0, [], []
    for number, (drawing, pixels, target) in enumerate(jobs):
        # Each drawing needs its own name for its colours on a shared page.
        own = drawing.replace('id="g"', f'id="g{number}"').replace(
            "url(#g)", f"url(#g{number})"
        )
        tags.append(
            f'<div style="position:absolute;left:{x}px;top:0;'
            f'width:{pixels}px;height:{pixels}px">{own}</div>'
        )
        places.append((x, pixels, target))
        x += pixels
    with tempfile.TemporaryDirectory() as temp:
        page = pathlib.Path(temp, "icons.html")
        page.write_text(
            "<style>*{margin:0;padding:0}svg{display:block}</style>" + "".join(tags)
        )
        sheet = pathlib.Path(temp, "sheet.png")
        subprocess.run(
            [CHROME, "--headless=new", f"--user-data-dir={temp}/profile",
             "--hide-scrollbars", "--force-device-scale-factor=1",
             "--default-background-color=00000000", f"--window-size={x},600",
             f"--screenshot={sheet}", page.as_uri()],
            check=True, capture_output=True,
        )
        whole = Image.open(sheet).convert("RGBA")
        for left, pixels, target in places:
            target.parent.mkdir(parents=True, exist_ok=True)
            whole.crop((left, 0, left + pixels, pixels)).save(target, optimize=True)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text('<?xml version="1.0" encoding="utf-8"?>\n' + text)


def main():
    jobs = []
    for flavour, parts, colours in [
        ("main", GAUGE, STORE),
        ("dev", GAUGE + DEV_BAR, DEV),
    ]:
        res = APP / flavour / "res"
        white = dict(dial="#FFFFFFFF", needle="#FFFFFFFF")
        write(res / "drawable/ic_launcher_foreground.xml", vector(parts, colours))
        write(res / "drawable/ic_launcher_monochrome.xml", vector(parts, white))
        write(res / "drawable/ic_launcher_background.xml", background(colours))
        if flavour == "main":
            for name in ("ic_launcher", "ic_launcher_round"):
                write(res / f"mipmap-anydpi-v26/{name}.xml", ADAPTIVE)
            named = dict(dial="@color/splash_dial", needle="@color/splash_needle")
            # 288 dp is the size Android 12 and later give the start screen.
            write(res / "drawable/splash_mark.xml", vector(parts, named, 288))
        for density, pixels in dict(
            mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192
        ).items():
            for name, clip in [("ic_launcher", "square"), ("ic_launcher_round", "round")]:
                jobs.append((svg(parts, colours, clip=clip), pixels,
                             res / f"mipmap-{density}/{name}.png"))
    (HERE / "icon.svg").write_text(svg(GAUGE, STORE, size="512"))
    jobs.append((svg(GAUGE, STORE), 512, HERE / "store-icon-512.png"))
    pictures(jobs)


main()
