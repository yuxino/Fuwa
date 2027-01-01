#!/bin/zsh
set -euo pipefail

FUWA_SCRIPT_DIR="${0:A:h}"
FUWA_PROJECT_DIR="${FUWA_SCRIPT_DIR:h}"
FUWA_OUTPUT_DIR="${FUWA_OUTPUT_DIR:-${FUWA_PROJECT_DIR}/dist}"
FUWA_OUTPUT_DIR="${FUWA_OUTPUT_DIR:A}"
FUWA_STAGE="${FUWA_OUTPUT_DIR}/.fuwa-package"
FUWA_APP_DIR="${FUWA_STAGE}/Fuwa.app"
FUWA_CONTENTS_DIR="${FUWA_APP_DIR}/Contents"
FUWA_MACOS_DIR="${FUWA_CONTENTS_DIR}/MacOS"
FUWA_RESOURCES_DIR="${FUWA_CONTENTS_DIR}/Resources"
FUWA_FRAMEWORKS_DIR="${FUWA_CONTENTS_DIR}/Frameworks"
FUWA_SDK_15="/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk"
FUWA_BUILD_UNIVERSAL="${FUWA_BUILD_UNIVERSAL:-1}"

verify_universal_binary() {
    local FUWA_BINARY="$1"
    if ! /usr/bin/lipo "${FUWA_BINARY}" -verify_arch arm64 x86_64; then
        print -u2 -r -- "error: expected an arm64 and x86_64 universal binary: ${FUWA_BINARY}"
        exit 1
    fi
}

case "${FUWA_BUILD_UNIVERSAL}" in
    0|1) ;;
    *)
        print -u2 -r -- "error: FUWA_BUILD_UNIVERSAL must be 0 or 1"
        exit 2
        ;;
esac

refuse_running_bundle() {
    local app="$FUWA_OUTPUT_DIR/Fuwa.app"
    local FUWA_EXECUTABLE="$app/Contents/MacOS/Fuwa"
    local FUWA_USING_PIDS=""
    if [[ -L "$app" || ( -e "$app" && ( ! -d "$app" || -L "$app/Contents" ||
          -L "$app/Contents/MacOS" || -L "$FUWA_EXECUTABLE" ||
          ! -f "$FUWA_EXECUTABLE" || ! -x "$FUWA_EXECUTABLE" ) ) ]]; then
        print -u2 -r -- "error: unexpected package output: $app"
        exit 1
    fi
    if [[ -f "${FUWA_EXECUTABLE}" ]]; then
        FUWA_USING_PIDS="$(/usr/sbin/lsof -t "${FUWA_EXECUTABLE}" 2>/dev/null || true)"
    fi
    if [[ -n "${FUWA_USING_PIDS}" ]]; then
        print -u2 -r -- "error: package output is in use: ${FUWA_OUTPUT_DIR}/Fuwa.app (PID ${FUWA_USING_PIDS//$'\n'/, })"
        print -u2 -r -- "Set FUWA_OUTPUT_DIR to a separate release directory before packaging."
        exit 1
    fi
}

refuse_running_bundle
FUWA_CODESIGN_IDENTITY="$("${FUWA_SCRIPT_DIR}/codesign-identity.sh")"

if [[ -d "${FUWA_SDK_15}" ]]; then
    export SDKROOT="${FUWA_SDK_15}"
fi

export CLANG_MODULE_CACHE_PATH="/private/tmp/fuwa-package-clang-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="/private/tmp/fuwa-package-swift-cache"

cd "${FUWA_PROJECT_DIR}"
# SwiftPM stores binary artifacts by package identity and target. A sibling
# left by an earlier resolution may also contain Sparkle.xcframework.
FUWA_SPARKLE_FRAMEWORK_SOURCE="${FUWA_PROJECT_DIR}/.build/artifacts/sparkle/Sparkle/Sparkle.xcframework/macos-arm64_x86_64/Sparkle.framework"
sparkle_framework_is_resolved() {
    [[ -d "${FUWA_SPARKLE_FRAMEWORK_SOURCE}" && ! -L "${FUWA_SPARKLE_FRAMEWORK_SOURCE}" &&
        -f "${FUWA_SPARKLE_FRAMEWORK_SOURCE}/Versions/B/Sparkle" ]]
}

if [[ "${FUWA_BUILD_UNIVERSAL}" == "1" ]]; then
    FUWA_ARCH_BINARIES=()
    for FUWA_ARCH in arm64 x86_64; do
        swift build \
            --disable-sandbox \
            --configuration release \
            --product Fuwa \
            --arch "${FUWA_ARCH}" \
            -Xswiftc -Osize \
            -Xswiftc -strict-concurrency=complete \
            -Xswiftc -warnings-as-errors
        FUWA_ARCH_BIN_DIR="$(swift build \
            --disable-sandbox \
            --configuration release \
            --arch "${FUWA_ARCH}" \
            --show-bin-path)"
        FUWA_ARCH_BINARIES+=("${FUWA_ARCH_BIN_DIR}/Fuwa")
        if ! sparkle_framework_is_resolved; then
            print -u2 -r -- "error: Sparkle.framework was not resolved for ${FUWA_ARCH}"
            exit 1
        fi
    done
else
    swift build \
        --disable-sandbox \
        --configuration release \
        --product Fuwa \
        -Xswiftc -Osize \
        -Xswiftc -strict-concurrency=complete \
        -Xswiftc -warnings-as-errors
    FUWA_BIN_DIR="$(swift build \
        --disable-sandbox \
        --configuration release \
        --product Fuwa \
        --show-bin-path)"
    FUWA_BINARY_SOURCE="${FUWA_BIN_DIR}/Fuwa"
    if ! sparkle_framework_is_resolved; then
        print -u2 -r -- "error: Sparkle.framework was not resolved"
        exit 1
    fi
fi
FUWA_VERSION="$(/usr/libexec/PlistBuddy \
    -c 'Print :CFBundleShortVersionString' \
    "${FUWA_PROJECT_DIR}/Resources/Info.plist")"
if [[ -z "$FUWA_VERSION" || "$FUWA_VERSION" == */* ]]; then
    print -u2 -- "error: invalid archive version"
    exit 1
fi
FUWA_ARCHIVE_NAME="Fuwa-$FUWA_VERSION.dmg"
FUWA_ARCHIVE_PATH="$FUWA_STAGE/$FUWA_ARCHIVE_NAME"
FUWA_OUTPUTS=(Fuwa.app "$FUWA_ARCHIVE_NAME" "$FUWA_ARCHIVE_NAME.sha256")
FUWA_PREVIOUS="$FUWA_STAGE/previous"
FUWA_PUBLISHING=0

check_archive_outputs() {
    local file
    for file in "$FUWA_OUTPUT_DIR/$FUWA_ARCHIVE_NAME" "$FUWA_OUTPUT_DIR/$FUWA_ARCHIVE_NAME.sha256"; do
        if [[ -L "$file" || ( -e "$file" && ! -f "$file" ) ]]; then
            print -u2 -r -- "error: unexpected package output: $file"
            exit 1
        fi
    done
}
check_archive_outputs

finish_package() {
    trap '' HUP INT QUIT TERM
    local name live saved failed=0
    if (( FUWA_PUBLISHING )); then
        # A signal can arrive just after rename. The staged name itself tells
        # us whether the new item reached the destination, even on first use.
        for name in "${FUWA_OUTPUTS[@]}"; do
            live="$FUWA_OUTPUT_DIR/$name"
            saved="$FUWA_PREVIOUS/$name"
            if [[ ! -e "$FUWA_STAGE/$name" ]]; then
                zf_mv "$live" "$FUWA_STAGE/$name" || { failed=1; continue; }
            fi
            if [[ -e "$saved" || -L "$saved" ]]; then
                zf_mv "$saved" "$live" || failed=1
            fi
        done
    fi
    if (( failed )); then
        print -u2 -r -- "error: incomplete rollback; retained $FUWA_STAGE for recovery"
        return 1
    fi
    rm -rf "$FUWA_STAGE"
}

# Reserve a fresh directory on the output volume. Never reuse or remove
# another invocation's staging area or an interrupted recovery.
zmodload -F zsh/files b:zf_mv
mkdir -p "$FUWA_OUTPUT_DIR"
mkdir -m 700 "$FUWA_STAGE"
trap finish_package EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 131' QUIT
trap 'exit 143' TERM

mkdir -p "${FUWA_MACOS_DIR}" "${FUWA_RESOURCES_DIR}" "${FUWA_FRAMEWORKS_DIR}"
if [[ "${FUWA_BUILD_UNIVERSAL}" == "1" ]]; then
    /usr/bin/lipo -create \
        "${FUWA_ARCH_BINARIES[@]}" \
        -output "${FUWA_MACOS_DIR}/Fuwa"
    verify_universal_binary "${FUWA_MACOS_DIR}/Fuwa"
else
    cp "${FUWA_BINARY_SOURCE}" "${FUWA_MACOS_DIR}/Fuwa"
fi
/usr/bin/ditto \
    "${FUWA_SPARKLE_FRAMEWORK_SOURCE}" \
    "${FUWA_FRAMEWORKS_DIR}/Sparkle.framework"
FUWA_EMBEDDED="$FUWA_FRAMEWORKS_DIR/Sparkle.framework"
if [[ ! -s "$FUWA_EMBEDDED/Sparkle" || ! "$FUWA_EMBEDDED/Sparkle" -ef "$FUWA_EMBEDDED/Versions/B/Sparkle" ||
      ! -s "$FUWA_EMBEDDED/Resources/Info.plist" ]]; then
    print -u2 -- "error: incomplete Sparkle.framework copy"
    exit 1
fi
# SwiftPM needs these declarations when compiling, but the embedded framework
# only needs its runtime code and resources. Trim the distributable copy before
# signing it; preserve the resolved framework and all updater helpers in full.
for FUWA_DEVELOPMENT_DIRECTORY in Headers PrivateHeaders Modules; do
    rm -rf \
        "${FUWA_FRAMEWORKS_DIR}/Sparkle.framework/${FUWA_DEVELOPMENT_DIRECTORY}" \
        "${FUWA_FRAMEWORKS_DIR}/Sparkle.framework/Versions/B/${FUWA_DEVELOPMENT_DIRECTORY}"
done
cp -R \
    "${FUWA_PROJECT_DIR}/Resources/AppIcon.icns" \
    "${FUWA_PROJECT_DIR}/Resources/FuwaPortrait.png" \
    "${FUWA_PROJECT_DIR}"/Resources/*.lproj \
    "${FUWA_RESOURCES_DIR}/"
cp "${FUWA_PROJECT_DIR}/Resources/Info.plist" "${FUWA_CONTENTS_DIR}/Info.plist"
chmod +x "${FUWA_MACOS_DIR}/Fuwa"

# Strip only the distributable copy. Keep SwiftPM's build output intact so
# local crash reports and profiling sessions retain their diagnostic symbols.
/usr/bin/strip -x "${FUWA_MACOS_DIR}/Fuwa"

if [[ "${FUWA_BUILD_UNIVERSAL}" == "1" ]]; then
    verify_universal_binary "${FUWA_MACOS_DIR}/Fuwa"
fi

plutil -lint "${FUWA_CONTENTS_DIR}/Info.plist"
/usr/bin/lipo \
    "${FUWA_FRAMEWORKS_DIR}/Sparkle.framework/Versions/B/Sparkle" \
    -verify_arch arm64 x86_64

if ! /usr/bin/otool -l "${FUWA_MACOS_DIR}/Fuwa" \
    | /usr/bin/grep -F '@executable_path/../Frameworks' >/dev/null; then
    print -u2 -r -- "error: packaged binary has no Frameworks runpath"
    exit 1
fi

FUWA_IDENTITY_DESCRIPTION="$(
    /usr/bin/security find-identity -v -p codesigning \
        | /usr/bin/grep -F "${FUWA_CODESIGN_IDENTITY}" \
        | /usr/bin/head -n 1
)"
case "${FUWA_CODESIGN_TIMESTAMP:-auto}" in
    auto)
        if [[ "${FUWA_IDENTITY_DESCRIPTION}" == *'"Developer ID Application:'* ]]; then
            FUWA_TIMESTAMP_ARGUMENT="--timestamp"
        else
            FUWA_TIMESTAMP_ARGUMENT="--timestamp=none"
        fi
        ;;
    1) FUWA_TIMESTAMP_ARGUMENT="--timestamp" ;;
    0) FUWA_TIMESTAMP_ARGUMENT="--timestamp=none" ;;
    *)
        print -u2 -r -- "error: FUWA_CODESIGN_TIMESTAMP must be auto, 1, or 0"
        exit 2
        ;;
esac
codesign \
    --force \
    --deep \
    --options runtime \
    "${FUWA_TIMESTAMP_ARGUMENT}" \
    --sign "${FUWA_CODESIGN_IDENTITY}" \
    "${FUWA_APP_DIR}"

# Library Validation matches Apple Team IDs, not a self-signed certificate's
# fingerprint. A stable local identity has no Team ID, so even our own signed
# Sparkle framework would otherwise abort in dyld before main. Keep the rest of
# Hardened Runtime enabled; Apple team-signed builds need no exception.
FUWA_SIGNED_TEAM_ID="$(
    codesign --display --verbose=4 "${FUWA_APP_DIR}" 2>&1 \
        | /usr/bin/sed -n 's/^TeamIdentifier=//p'
)"
if [[ "${FUWA_SIGNED_TEAM_ID}" == "not set" ]]; then
    # Re-sign only the host, without propagating its exception to the helpers.
    codesign --force --options runtime "${FUWA_TIMESTAMP_ARGUMENT}" \
        --entitlements "${FUWA_PROJECT_DIR}/Resources/LocalSigning.entitlements" \
        --sign "${FUWA_CODESIGN_IDENTITY}" "${FUWA_APP_DIR}"
elif [[ -z "${FUWA_SIGNED_TEAM_ID}" ]]; then
    print -u2 -r -- "error: unable to determine the signed application's Team ID"
    exit 1
fi

codesign --verify --deep --strict --verbose=2 "${FUWA_APP_DIR}"
FUWA_CODESIGN_IDENTITY="${FUWA_CODESIGN_IDENTITY}" \
    "${FUWA_SCRIPT_DIR}/verify-framework-loading.sh" "${FUWA_APP_DIR}"
FUWA_DESIGNATED_REQUIREMENT="$(
    codesign --display --requirements - "${FUWA_APP_DIR}" 2>&1 \
        | /usr/bin/sed -n 's/^#*[[:space:]]*designated => //p'
)"
if [[ -z "${FUWA_DESIGNATED_REQUIREMENT}" ]]; then
    print -u2 -r -- "error: packaged app has no designated requirement"
    exit 1
fi
if [[ "${FUWA_DESIGNATED_REQUIREMENT:l}" == *cdhash* ]]; then
    print -u2 -r -- "error: stable package unexpectedly has a build-specific cdhash requirement"
    exit 1
fi
FUWA_CODESIGN_IDENTITY="${FUWA_CODESIGN_IDENTITY}" \
    "${FUWA_SCRIPT_DIR}/package-dmg.sh" "${FUWA_APP_DIR}" "${FUWA_ARCHIVE_PATH}"

# Validate the complete set before moving any previous item.
if [[ ! -d "$FUWA_APP_DIR" || -L "$FUWA_APP_DIR" || ! -x "$FUWA_MACOS_DIR/Fuwa" ||
      ! -f "$FUWA_ARCHIVE_PATH" || -L "$FUWA_ARCHIVE_PATH" || ! -s "$FUWA_ARCHIVE_PATH" ||
      ! -f "$FUWA_ARCHIVE_PATH.sha256" || -L "$FUWA_ARCHIVE_PATH.sha256" ]]; then
    print -u2 -- "error: incomplete package output"
    exit 1
fi
FUWA_HASH="$(/usr/bin/openssl dgst -sha256 < "$FUWA_ARCHIVE_PATH")"
FUWA_HASH="${FUWA_HASH##* }"
FUWA_CHECKSUM="$(< "$FUWA_ARCHIVE_PATH.sha256")"
if [[ ${#FUWA_HASH} != 64 || ( "$FUWA_CHECKSUM" != "$FUWA_HASH  $FUWA_ARCHIVE_NAME" &&
      "$FUWA_CHECKSUM" != "$FUWA_HASH *$FUWA_ARCHIVE_NAME" ) ]]; then
    print -u2 -- "error: invalid package checksum"
    exit 1
fi

# Backups are removed on success. Reject unexpected objects before any rename.
refuse_running_bundle
check_archive_outputs
mkdir "$FUWA_PREVIOUS"
FUWA_PUBLISHING=1
for name in "${FUWA_OUTPUTS[@]}"; do
    live="$FUWA_OUTPUT_DIR/$name"
    if [[ -e "$live" ]]; then
        zf_mv "$live" "$FUWA_PREVIOUS/$name" || exit $?
    fi
    zf_mv "$FUWA_STAGE/$name" "$live" || exit $?
done
FUWA_PUBLISHING=0

echo "Built $FUWA_OUTPUT_DIR/Fuwa.app"
echo "Archived $FUWA_OUTPUT_DIR/$FUWA_ARCHIVE_NAME"
echo "Signing identity: ${FUWA_CODESIGN_IDENTITY}"
echo "Designated requirement: ${FUWA_DESIGNATED_REQUIREMENT}"
