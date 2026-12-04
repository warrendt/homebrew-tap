#!/usr/bin/env bash
# Shared signing, notarization, stapling, archiving, and verification helper
# for macOS casks in warrendt/homebrew-tap.
#
# Never prints secrets. Does not push tags or publish GitHub releases.
#
# Example (full signed + notarized release archive):
#   scripts/release-cask-app.sh \
#     --app "/Volumes/Macintosh SSD/Repos/stressbar/dist/StressBar.app" \
#     --name StressBar --version 0.1.0 --arch arm64 --format zip \
#     --entitlements "/Volumes/Macintosh SSD/Repos/stressbar/Scripts/StressBar.entitlements" \
#     --resign --notary-profile wdt-notary \
#     --out-dir ./release-out
#
# Example (local Developer ID build before notarytool profile is configured):
#   scripts/release-cask-app.sh \
#     --app "/Volumes/Macintosh SSD/Repos/stressbar/dist/StressBar.app" \
#     --name StressBar --version 0.1.0 --arch arm64 --format zip \
#     --allow-unnotarized --out-dir ./release-out
set -euo pipefail

APP_PATH=""
ARCHIVE_NAME=""
VERSION=""
ARCH="arm64"
FORMAT="zip"
OUT_DIR=""
IDENTITY="${CODESIGN_IDENTITY:-Developer ID Application: Warren du Toit (DN6262TE7P)}"
ENTITLEMENTS=""
RESIGN=0
NOTARY_PROFILE="${NOTARYTOOL_PROFILE:-}"
ALLOW_UNNOTARIZED=0

usage()
{
  sed -n '2,21p' "$0"
}

while [[ $# -gt 0 ]]
do
  case "$1" in
    --app)
      APP_PATH="${2:-}"
      shift 2
      ;;
    --name)
      ARCHIVE_NAME="${2:-}"
      shift 2
      ;;
    --version)
      VERSION="${2:-}"
      shift 2
      ;;
    --arch)
      ARCH="${2:-}"
      shift 2
      ;;
    --format)
      FORMAT="${2:-}"
      shift 2
      ;;
    --out-dir)
      OUT_DIR="${2:-}"
      shift 2
      ;;
    --identity)
      IDENTITY="${2:-}"
      shift 2
      ;;
    --entitlements)
      ENTITLEMENTS="${2:-}"
      shift 2
      ;;
    --resign)
      RESIGN=1
      shift
      ;;
    --notary-profile)
      NOTARY_PROFILE="${2:-}"
      shift 2
      ;;
    --allow-unnotarized)
      ALLOW_UNNOTARIZED=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
done

if [[ -z "${APP_PATH}" || -z "${ARCHIVE_NAME}" || -z "${VERSION}" || -z "${OUT_DIR}" ]]
then
  echo "Error: --app, --name, --version, and --out-dir are required." >&2
  exit 2
fi

if [[ ! -d "${APP_PATH}" ]]
then
  echo "Error: app bundle not found: ${APP_PATH}" >&2
  exit 1
fi

case "${FORMAT}" in
  zip | dmg) ;;
  *)
    echo "Error: --format must be zip or dmg (got: ${FORMAT})" >&2
    exit 2
    ;;
esac

if [[ -z "${NOTARY_PROFILE}" && "${ALLOW_UNNOTARIZED}" -ne 1 ]]
then
  echo "Error: --notary-profile is required for Homebrew-ready releases." >&2
  echo "       Store credentials once with:" >&2
  echo "         xcrun notarytool store-credentials \"wdt-notary\" --key /path/to/AuthKey_KEYID.p8 --key-id KEYID --issuer ISSUER_UUID" >&2
  echo "       Or pass --allow-unnotarized for local pre-notarization verification." >&2
  exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

APP_BASENAME="$(basename "${APP_PATH}")"
STAGED_APP="${WORK_DIR}/${APP_BASENAME}"
ditto "${APP_PATH}" "${STAGED_APP}"
find "${STAGED_APP}" -name '._*' -delete 2>/dev/null || true

if [[ "${RESIGN}" -eq 1 ]]
then
  IDENTITIES="$(security find-identity -v -p codesigning)"
  if ! grep -qF "${IDENTITY}" <<<"${IDENTITIES}"
  then
    echo "Error: signing identity not found in Keychain: ${IDENTITY}" >&2
    exit 1
  fi

  MAIN_EXEC="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "${STAGED_APP}/Contents/Info.plist" 2>/dev/null || true)"
  NESTED_LIST="${WORK_DIR}/nested.txt"
  find "${STAGED_APP}/Contents" \( -type f \( -perm -111 -o -name '*.dylib' \) -o -type d \( -name '*.framework' -o -name '*.xpc' \) \) -print0 >"${NESTED_LIST}"

  # Sign nested executables/frameworks/dylibs inside-out before signing the bundle
  while IFS= read -r -d '' nested
  do
    NESTED_BASE="$(basename "${nested}")"
    if [[ "${nested}" != "${STAGED_APP}/Contents/MacOS/"* ]] || [[ "${NESTED_BASE}" != "${MAIN_EXEC}" ]]
    then
      codesign --force --options runtime --timestamp --sign "${IDENTITY}" "${nested}"
    fi
  done <"${NESTED_LIST}"

  SIGN_ARGS=(--force --options runtime --timestamp --sign "${IDENTITY}")
  if [[ -n "${ENTITLEMENTS}" ]]
  then
    SIGN_ARGS+=(--entitlements "${ENTITLEMENTS}")
  fi
  codesign "${SIGN_ARGS[@]}" "${STAGED_APP}"
fi

echo "==> codesign verify (${APP_BASENAME})"
codesign --verify --deep --strict --verbose=2 "${STAGED_APP}"

if [[ -n "${NOTARY_PROFILE}" ]]
then
  NOTARY_ZIP="${WORK_DIR}/${ARCHIVE_NAME}-notary-submit.zip"
  echo "==> Submitting ${APP_BASENAME} to Apple notarization service (profile: ${NOTARY_PROFILE})"
  ditto -c -k --sequesterRsrc --keepParent "${STAGED_APP}" "${NOTARY_ZIP}"
  xcrun notarytool submit "${NOTARY_ZIP}" --keychain-profile "${NOTARY_PROFILE}" --wait

  echo "==> Stapling notarization ticket to ${APP_BASENAME}"
  xcrun stapler staple "${STAGED_APP}"
  xcrun stapler validate "${STAGED_APP}"
  spctl -a -vv -t exec "${STAGED_APP}"
else
  echo "==> Notarization skipped (--allow-unnotarized); running diagnostic checks"
  spctl -a -vv -t exec "${STAGED_APP}" 2>&1 || true
  xcrun stapler validate "${STAGED_APP}" 2>&1 || true
fi

mkdir -p "${OUT_DIR}"
OUT_BASE="${ARCHIVE_NAME}-${VERSION}-macos-${ARCH}"
if [[ "${FORMAT}" == "zip" ]]
then
  OUT_FILE="${OUT_DIR}/${OUT_BASE}.zip"
  rm -f "${OUT_FILE}"
  ditto -c -k --sequesterRsrc --keepParent "${STAGED_APP}" "${OUT_FILE}"
else
  OUT_FILE="${OUT_DIR}/${OUT_BASE}.dmg"
  DMG_STAGE="${WORK_DIR}/dmg-stage"
  mkdir -p "${DMG_STAGE}"
  ditto "${STAGED_APP}" "${DMG_STAGE}/${APP_BASENAME}"
  ln -s /Applications "${DMG_STAGE}/Applications"
  rm -f "${OUT_FILE}"
  hdiutil create -volname "${ARCHIVE_NAME}" -srcfolder "${DMG_STAGE}" -ov -format UDZO "${OUT_FILE}" >/dev/null
  if [[ -n "${NOTARY_PROFILE}" ]]
  then
    codesign --force --timestamp --sign "${IDENTITY}" "${OUT_FILE}"
    xcrun notarytool submit "${OUT_FILE}" --keychain-profile "${NOTARY_PROFILE}" --wait
    xcrun stapler staple "${OUT_FILE}"
    xcrun stapler validate "${OUT_FILE}"
  fi
fi

SHA_LINE="$(shasum -a 256 "${OUT_FILE}")"
SHA="${SHA_LINE%% *}"
OUT_BASENAME="$(basename "${OUT_FILE}")"
printf '%s  %s\n' "${SHA}" "${OUT_BASENAME}" >"${OUT_FILE}.sha256"

echo ""
echo "Artifact: ${OUT_FILE}"
echo "SHA-256:  ${SHA}"
echo "Checksum: ${OUT_FILE}.sha256"
if [[ -z "${NOTARY_PROFILE}" ]]
then
  echo "Status:   Developer ID signed (hardened runtime) — NOT YET NOTARIZED (Gatekeeper will reject until notarized)"
else
  echo "Status:   Developer ID signed, notarized, stapled, and Gatekeeper verified"
fi
