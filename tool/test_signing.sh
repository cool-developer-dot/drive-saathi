#!/bin/bash
# Proves that a store build cannot be signed with anything but the upload key.
# Uses throwaway keys in a temporary folder. Refuses to run where a real
# android/key.properties exists, so that it never touches one.
set -euo pipefail
cd "$(dirname "$0")/../android"

if [[ -e key.properties || -L key.properties ]]; then
  echo "android/key.properties exists; run this in a copy without it."; exit 1
fi
temp="$(mktemp -d)"
trap 'rm -rf "$temp" key.properties' EXIT
failures=0

make_key() { # file, name
  keytool -genkeypair -keystore "$temp/$1" -storetype PKCS12 -alias upload \
    -keyalg RSA -keysize 2048 -validity 30 -dname "$2" \
    -storepass throwaway-test -keypass throwaway-test 2>/dev/null
}
settings() { # file, password
  printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=upload\nkeyPassword=%s\n' \
    "$temp/$1" "$2" "$2" > key.properties
}
expect() { # what, text that must be shown ("" = must pass), then the task
  local what="$1" text="$2" out status=0; shift 2
  out="$(./gradlew -q "$@" 2>&1)" || status=$?
  if [[ -z "$text" && $status -eq 0 ]] ||
     [[ -n "$text" && $status -ne 0 && "$out" == *"$text"* ]]; then
    echo "ok    $what"
  else
    echo "FAIL  $what"; echo "$out" | head -20; failures=$((failures + 1))
  fi
  if [[ "$out" == *throwaway-test* || "$out" == *wrong-password* ]]; then
    echo "FAIL  the password was printed: $what"; failures=$((failures + 1))
  fi
}

make_key upload.jks "CN=Throwaway test key"
make_key renamed.jks "C=US, O=Android, CN=Android Debug"

expect "no key: the store build is refused" \
  "android/key.properties is missing" :app:preProdReleaseBuild
expect "no key: the dev build still works" "" :app:preDevReleaseBuild
settings renamed.jks throwaway-test
expect "the debug key under another name is refused" \
  "this is Android's debug key" :app:preProdReleaseBuild
settings upload.jks wrong-password
expect "a wrong password is refused" \
  "could not be opened" :app:preProdReleaseBuild
settings gone.jks throwaway-test
expect "a missing key file is refused" \
  "was not found" :app:preProdReleaseBuild
settings upload.jks throwaway-test
expect "a real upload key is accepted" "" :app:preProdReleaseBuild

exit $((failures > 0))
