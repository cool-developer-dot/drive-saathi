#!/bin/bash
# Makes the key that signs the store app, once. You type the password; it is
# not shown, not printed and not put on any command line.
#
#   key:       ~/DriveSaathi-keys/upload-keystore.jks (outside the project)
#   password:  android/key.properties (ignored by git, readable only by you)
#
# Keep a copy of both in your password manager.
set -euo pipefail

project="$(cd "$(dirname "$0")/.." && pwd)"
# The main copy of the project, also when run from another worktree.
main="$(git -C "$project" worktree list --porcelain | sed -n '1s/^worktree //p')"
main="${main:-$project}"
folder="${DRIVESAATHI_KEYS:-$HOME/DriveSaathi-keys}"
key="$folder/upload-keystore.jks"
settings="$main/android/key.properties"

if [[ -e "$key" || -e "$settings" ]]; then
  echo "Nothing was changed: a key or its settings already exist."
  echo "  $key"
  echo "  $settings"
  exit 1
fi

echo "Choose a password for the upload key: at least 12 letters or digits."
read -r -s -p "Password: " password; echo
read -r -s -p "Same password again: " again; echo
if [[ "$password" != "$again" ]]; then
  echo "The two passwords are different. Nothing was created."; exit 1
fi
if (( ${#password} < 12 )); then
  echo "That is shorter than 12. Nothing was created."; exit 1
fi
# A backslash has a meaning of its own in a .properties file.
if [[ "$password" == *\\* || "$password" == " "* || "$password" == *" " ]]; then
  echo "Please leave out backslashes, and spaces at the ends. Nothing was created."
  exit 1
fi

umask 077
mkdir -p "$folder"
# Through the environment, because other programs can read command lines.
DS_KEY_PASSWORD="$password" keytool -genkeypair \
  -keystore "$key" -storetype PKCS12 -alias upload \
  -keyalg RSA -keysize 4096 -validity 10950 \
  -dname "CN=DriveSaathi upload key" \
  -storepass:env DS_KEY_PASSWORD -keypass:env DS_KEY_PASSWORD
{
  printf 'storeFile=%s\n' "$key"
  printf 'storePassword=%s\n' "$password"
  printf 'keyAlias=upload\n'
  printf 'keyPassword=%s\n' "$password"
} > "$settings"
if [[ "$main" != "$project" ]]; then
  ln -s "$settings" "$project/android/key.properties"
fi
unset password again

echo
echo "Done. Now save these two in your password manager:"
echo "  1. the password you typed"
echo "  2. a copy of $key"
