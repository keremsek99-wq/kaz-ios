#!/bin/bash
# İmzalı arşiv, ardından Apple doğrulaması (varsayılan) ya da dahili TestFlight yüklemesi (UPLOAD=true).
# xtrace hiç açılmaz, secret değerleri hiç yazdırılmaz. Repo herkese açık.
set -eo pipefail
umask 077

cd "$(dirname "$0")/.."

APP_ID="com.keremsekerci.kaz"
FILTER_ID="${APP_ID}.filtre"
APP_GROUP="group.com.keremsekerci.kaz"
WORK="${RUNNER_TEMP}/kaz-signing"
KEYCHAIN_PATH="${WORK}/kaz.keychain-db"
KEY_DIR="${HOME}/.private_keys"
PROFILE_DIR="${HOME}/Library/MobileDevice/Provisioning Profiles"
INSTALLED=()

cleanup() {
  security delete-keychain "$KEYCHAIN_PATH" >/dev/null 2>&1 || true
  for file in "${INSTALLED[@]}"; do rm -f "$file"; done
  rm -f "${KEY_DIR}/AuthKey_${ASC_KEY_ID:-none}.p8"
  rm -rf "$WORK"
}
trap cleanup EXIT

MISSING=0
for secret in IOS_DIST_P12_BASE64 IOS_DIST_P12_PASSWORD ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8_BASE64 APPLE_TEAM_ID ASC_APP_ID
do
  if [ -z "${!secret:-}" ]; then
    echo "Eksik GitHub Actions secret: ${secret}"
    MISSING=1
  fi
done
if [ "$MISSING" -ne 0 ]; then exit 1; fi

rm -rf "$WORK"
mkdir -p "$WORK"

BUILD_NUMBER="$(( ${GITHUB_RUN_NUMBER:-1} * 100 + ${GITHUB_RUN_ATTEMPT:-1} ))"
echo "Build ${BUILD_NUMBER}"

printf '%s' "$IOS_DIST_P12_BASE64" | base64 --decode > "${WORK}/dist.p12"

# Profili getirir, denetler ve kurar. Sonucu PROFILE_NAME değişkenine yazar.
prepare_profile() {
  local bundle="$1" bundle_name="$2" profile_name="$3" label="$4"
  local file="${WORK}/${label}.mobileprovision" plist="${WORK}/profile-${label}.plist"
  local identifier group index=0 found=0 uuid dest

  python3 scripts/asc_signing.py "$bundle" "$bundle_name" "$profile_name" "${WORK}/dist.p12" "$file" APP_GROUPS
  security cms -D -i "$file" > "$plist"

  PROFILE_NAME="$(/usr/libexec/PlistBuddy -c 'Print :Name' "$plist")"
  case "$PROFILE_NAME" in
    ""|*[!A-Za-z0-9\ ._-]*)
      echo "${bundle}: profil adı boş ya da beklenmeyen karakter içeriyor."
      exit 1
      ;;
  esac

  identifier="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:application-identifier' "$plist" 2>/dev/null || true)"
  if [ "${identifier#*.}" != "$bundle" ]; then
    echo "${bundle}: profil başka bir bundle ID için."
    exit 1
  fi

  while group="$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.security.application-groups:${index}" "$plist" 2>/dev/null)" && [ -n "$group" ]; do
    if [ "$group" = "$APP_GROUP" ]; then found=1; fi
    index=$((index + 1))
  done
  if [ "$found" -ne 1 ]; then
    echo "App Group portalda atanmadı: ${bundle} profilinde ${APP_GROUP} yok."
    echo "Grubu portalda bu bundle ID'ye ata, '${profile_name}' profilini sil ve işi yeniden başlat. Yükleme yapılmadı."
    exit 1
  fi

  uuid="$(/usr/libexec/PlistBuddy -c 'Print :UUID' "$plist")"
  mkdir -p "$PROFILE_DIR"
  dest="${PROFILE_DIR}/${uuid}.mobileprovision"
  INSTALLED+=("$dest")
  cp "$file" "$dest"
  echo "Profil hazır: ${PROFILE_NAME} (${bundle}, App Group var)"
}

prepare_profile "$APP_ID" "Kaz" "Kaz App Store" app
NAME_APP="$PROFILE_NAME"
prepare_profile "$FILTER_ID" "Kaz Filtre" "Kaz Filtre App Store" filter
NAME_FILTER="$PROFILE_NAME"

KEYCHAIN_PASSWORD="$(openssl rand -base64 32)"
echo "::add-mask::${KEYCHAIN_PASSWORD}"
security create-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN_PATH"
security set-keychain-settings -lut 21600 "$KEYCHAIN_PATH"
security unlock-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN_PATH"
security import "${WORK}/dist.p12" -k "$KEYCHAIN_PATH" -P "$IOS_DIST_P12_PASSWORD" -f pkcs12 \
  -T /usr/bin/codesign -T /usr/bin/security
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KEYCHAIN_PASSWORD" "$KEYCHAIN_PATH" >/dev/null
security list-keychains -d user -s "$KEYCHAIN_PATH"
security default-keychain -s "$KEYCHAIN_PATH"

cat > Config/Signing.xcconfig <<XCCONFIG
KAZ_PROFILE_APP = ${NAME_APP}
KAZ_PROFILE_FILTER = ${NAME_FILTER}
XCCONFIG

# testFlightInternalTestingOnly: paketi yalnızca dahili test için işaretler.
cat > "${WORK}/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>signingStyle</key>
	<string>manual</string>
	<key>teamID</key>
	<string>${APPLE_TEAM_ID}</string>
	<key>uploadSymbols</key>
	<true/>
	<key>destination</key>
	<string>export</string>
	<key>manageAppVersionAndBuildNumber</key>
	<false/>
	<key>testFlightInternalTestingOnly</key>
	<true/>
	<key>provisioningProfiles</key>
	<dict>
		<key>${APP_ID}</key>
		<string>${NAME_APP}</string>
		<key>${FILTER_ID}</key>
		<string>${NAME_FILTER}</string>
	</dict>
</dict>
</plist>
PLIST

echo "İmzalı arşiv alınıyor."
xcodebuild archive \
  -project Kaz.xcodeproj \
  -scheme Kaz \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "${WORK}/Kaz.xcarchive" \
  -derivedDataPath "${WORK}/DerivedData" \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY="Apple Distribution"

echo "Paket çıkarılıyor."
xcodebuild -exportArchive \
  -archivePath "${WORK}/Kaz.xcarchive" \
  -exportPath "${WORK}/export" \
  -exportOptionsPlist "${WORK}/ExportOptions.plist"

IPA="$(find "${WORK}/export" -name '*.ipa' -print -quit)"
if [ -z "$IPA" ]; then
  echo "Export ipa üretmedi."
  exit 1
fi

mkdir -p "$KEY_DIR"
printf '%s' "$ASC_KEY_P8_BASE64" | base64 --decode > "${KEY_DIR}/AuthKey_${ASC_KEY_ID}.p8"

if [ "${UPLOAD:-false}" != "true" ]; then
  xcrun altool --validate-app -f "$IPA" -t ios --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
  echo "Apple doğrulaması geçti: build ${BUILD_NUMBER}. Yükleme yapılmadı."
  exit 0
fi

xcrun altool --upload-app -f "$IPA" -t ios --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
echo "Yüklendi: build ${BUILD_NUMBER}. Apple işlemeyi bitirince dahili TestFlight'ta görünür."
