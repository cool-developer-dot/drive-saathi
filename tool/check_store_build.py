#!/usr/bin/env python3
"""Looks inside a finished store build, not at the code it came from.

    python3 tool/check_store_build.py app-prod-release.apk            # CI
    python3 tool/check_store_build.py --upload app-prod-release.apk \\
        app-prod-release.aab                                          # before Play

With --upload the files must also be signed with a key that is not Android's
debug key, hold the real support address and privacy page, and know the
Firebase project that feedback and crash reports go to. Ads are either all set
up or all off: a mix of real and test numbers is always refused.
"""
import os
import pathlib
import re
import struct
import subprocess
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
# Texts and names that only developer tools have.
DEVELOPER_ONLY = [
    b"Component gallery", b"Developer build only", b"Run reminder check",
    b"Alert time (dev)", b"ComponentGallery", b"Make a test error",
]
# Google's own publisher number, in the test ads.
TEST_ADS = "3940256099942544"
problems = []


def check(ok, what):
    print(("ok    " if ok else "FAIL  ") + what)
    if not ok:
        problems.append(what)


def tool(name):
    sdk = os.environ.get("ANDROID_HOME") or pathlib.Path.home() / "Library/Android/sdk"
    found = sorted(
        pathlib.Path(sdk, "build-tools").glob(f"*/{name}"),
        key=lambda p: [int(n) for n in re.findall(r"\d+", p.parent.name)],
    )
    if not found:
        sys.exit(f"{name} was not found in the Android SDK")
    return str(found[-1])


def run(*command):
    done = subprocess.run(command, capture_output=True, text=True)
    return done.returncode, done.stdout + done.stderr


def smallest_page(library):
    """The smallest alignment of the parts Android loads (64-bit files)."""
    start, = struct.unpack_from("<Q", library, 32)
    size, count = struct.unpack_from("<HH", library, 54)
    return min(
        struct.unpack_from("<Q", library, start + i * size + 48)[0]
        for i in range(count)
        if struct.unpack_from("<I", library, start + i * size)[0] == 1
    )


def check_ads(path, app_ids, ad_units):
    """The app shows ads only when all three numbers are real and ours."""
    owners = {re.search(r"pub-(\d+)", i)[1] for i in app_ids | ad_units}
    if owners == {TEST_ADS}:
        print("note  ads are not set up: no ads, and Pro is not offered (store/ads.md)")
        return
    check(
        len(app_ids) == 1 and len(ad_units) == 2 and len(owners) == 1,
        f"{path.name}: three ad numbers from one AdMob account"
        f" {sorted(app_ids | ad_units)}",
    )


def check_contents(path, upload):
    with zipfile.ZipFile(path) as files:
        libraries = {n: files.read(n) for n in files.namelist() if n.endswith(".so")}
        # Android's text table: readable as it is in both kinds of file.
        # Kept with two bytes per letter in an .apk.
        manifest = b"".join(
            files.read(n) for n in files.namelist()
            if n.endswith("AndroidManifest.xml")
        ).replace(b"\0", b"")
        texts = b"".join(
            files.read(n) for n in files.namelist()
            if n.endswith(("resources.arsc", "resources.pb"))
        )
    known = b"google_app_id" in texts and b"demo-drivesaathi" not in texts
    if upload:
        check(known, f"{path.name}: knows its Firebase project (store/firebase.md)")
    elif not known:
        print("note  no real Firebase project: feedback cannot be sent")
    small = [
        name for name, data in libraries.items()
        if re.search("arm64-v8a|x86_64", name) and smallest_page(data) < 16384
    ]
    check(libraries and not small, f"{path.name}: 16 KB memory pages {small or ''}")
    code = {n: d for n, d in libraries.items() if n.endswith("libapp.so")}
    left = {t.decode() for t in DEVELOPER_ONLY for d in code.values() if t in d}
    check(code and not left, f"{path.name}: no developer tools {left or ''}")
    check_ads(
        path,
        {i.decode() for i in re.findall(rb"ca-app-pub-\d+~\d+", manifest)},
        {
            i.decode() for data in code.values()
            for i in re.findall(rb"ca-app-pub-\d+/\d+", data)
        },
    )
    if any(b"example.com" in data for data in code.values()):
        what = "the support email and privacy page are still examples"
        if upload:
            check(False, f"{path.name}: {what} (lib/app/app_links.dart)")
        else:
            print(f"note  {what}")


def check_apk(path, upload):
    _, badging = run(tool("aapt2"), "dump", "badging", str(path))
    version = re.search(
        r"^version: (\S+)\+(\d+)$", (ROOT / "pubspec.yaml").read_text(), re.M
    )
    check(
        f"name='com.drivesaathi.app' versionCode='{version[2]}'"
        f" versionName='{version[1]}'" in badging,
        f"com.drivesaathi.app, version {version[1]}, build {version[2]}",
    )
    check("application-label:'DriveSaathi'\n" in badging, "the name is DriveSaathi")
    check("application-debuggable" not in badging, "cannot be opened with a debugger")
    check("minSdkVersion:'24'" in badging, "Android 7 and later")
    check("targetSdkVersion:'36'" in badging, "made for Android 16 (API 36)")
    has = set(re.findall(r"uses-permission[^:]*: name='([^']+)'", badging))
    allowed = {
        line.split()[0]
        for line in (ROOT / "store/permissions.txt").read_text().splitlines()
        if line.strip() and not line.startswith("#")
    }
    check(has == allowed, f"permissions as listed {sorted(has ^ allowed) or ''}")
    status, _ = run(tool("zipalign"), "-c", "-P", "16", "4", str(path))
    check(status == 0, f"{path.name}: packed for 16 KB memory pages")
    status, signer = run(tool("apksigner"), "verify", "--print-certs", str(path))
    if upload:
        check(status == 0 and "CN=Android Debug" not in signer, f"{path.name}: signed")
    else:
        check("CN=Android Debug" not in signer, "not signed with the debug key")


def main():
    arguments = sys.argv[1:]
    upload = "--upload" in arguments
    paths = [pathlib.Path(a) for a in arguments if not a.startswith("--")]
    if not paths:
        sys.exit(__doc__)
    for path in paths:
        check_contents(path, upload)
        if path.suffix == ".apk":
            check_apk(path, upload)
        elif upload:
            _, signer = run("keytool", "-printcert", "-jarfile", str(path))
            check(
                "Owner:" in signer and "CN=Android Debug" not in signer,
                f"{path.name}: signed",
            )
    if problems:
        sys.exit(f"{len(problems)} to fix. Do not upload this build.")


main()
