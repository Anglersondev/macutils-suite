#!/bin/zsh
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Vorssaint
# Modifications Copyright (C) 2026 Anglerson

# Builds MacUtils Suite, assembles the .app bundle, signs it and (with --install)
# installs it into /Applications.
#
# The bundle is staged in a temporary directory outside ~/Documents: folders synced
# by File Provider gain xattrs (com.apple.provenance etc.) that invalidate codesign.
set -euo pipefail
cd "$(dirname "$0")"

# The icon catalog and the bundle are staged in temp dirs; sweep both however
# the script ends.
ICON_TMP=""
STAGE_TMP=""

cleanup() {
    [[ -n "$ICON_TMP" ]] && rm -rf "$ICON_TMP"
    [[ -n "$STAGE_TMP" ]] && rm -rf "$STAGE_TMP"
    return 0
}
trap cleanup EXIT
# zsh runs the EXIT trap when the script is hung up, but not when it is
# interrupted or terminated; route those through exit so a Ctrl-C partway
# into the build sweeps like any other ending.
trap 'exit 1' INT TERM HUP

# Flags: --dev builds the local-only "MacUtils Suite (Developer)" variant (its own
# bundle id, so it coexists with the official app); --install puts it in /Applications.
DEV=0
INSTALL=0
TEST=0
TEST_ARGS=()
# Built for the Mac it runs on; --intel makes the Intel app on any Mac. The
# hardware answers, because a shell under Rosetta calls itself Intel.
HOST_ARCH=x86_64
[[ "$(sysctl -n hw.optional.arm64 2>/dev/null)" == "1" ]] && HOST_ARCH=arm64
ARCH="$HOST_ARCH"
for arg in "$@"; do
    case "$arg" in
        --dev)     DEV=1 ;;
        --install) INSTALL=1 ;;
        --intel)   ARCH=x86_64 ;;
        --test)    TEST=1 ;;
        --test-suite=*) TEST=1; TEST_ARGS+=("--suite=${arg#*=}") ;;
        --list-tests) TEST=1; TEST_ARGS+=(--list) ;;
    esac
done

if (( DEV )); then
    APP_NAME="MacUtils Suite (Developer)"
    EXECUTABLE="MacUtilsSuiteDeveloper"
    APP_BUNDLE_ID="dev.anglerson.macutilssuite.dev"
    BUILD_VARIANT_FLAGS=(-D MACUTILSSUITE_DEVELOPMENT)
    APP_OPTIMIZATION_FLAGS=(-Onone)
    BUILD_CONFIGURATION="debug"
else
    APP_NAME="MacUtils Suite"
    EXECUTABLE="MacUtilsSuite"
    APP_BUNDLE_ID="dev.anglerson.macutilssuite"
    BUILD_VARIANT_FLAGS=()
    APP_OPTIMIZATION_FLAGS=(-O)
    BUILD_CONFIGURATION="release"
fi
FAN_HELPER_ID="$APP_BUNDLE_ID.fan-control"
# Now Playing is read through /usr/bin/perl loading this library; see
# Sources/NowPlayingAdapter. Staged under Contents/Frameworks, signed on its own.
NOW_PLAYING_ADAPTER_ID="$APP_BUNDLE_ID.now-playing"
NOW_PLAYING_ADAPTER="libMacUtilsSuiteNowPlaying.dylib"
TARGET="$ARCH-apple-macosx14.0"
# Intel objects sit apart, so switching between the two never mixes them.
OBJECT_SUFFIX=""
[[ "$ARCH" == "x86_64" ]] && OBJECT_SUFFIX="-intel"
BUILD_JOBS="$(getconf _NPROCESSORS_ONLN)"
ENTITLEMENTS="Resources/MacUtilsSuite.entitlements"
LEGACY_IDENTITY="Anglerson Local Signing"
LOCAL_KEYCHAIN="$HOME/Library/Keychains/macutils-suite-local.keychain-db"
LOCAL_SIGN_ARGS=()
if [[ -f "$LOCAL_KEYCHAIN" ]]; then
    LEGACY_IDENTITY="MacUtils Suite Local Signing"
    LOCAL_SIGN_ARGS=(--keychain "$LOCAL_KEYCHAIN")
fi

developer_id_identity() {
    security find-identity -v -p codesigning 2>/dev/null \
        | grep 'Developer ID Application' \
        | head -1 \
        | sed -E 's/.*"(.*)".*/\1/' || true
}

# A find-identity listing also names certificates codesign then rejects (an
# expired one fails the build with errSecInternalComponent), and -v excludes
# every self-signed one; ask codesign itself with a throwaway copy of /bin/echo.
legacy_identity_installed() {
    local probe signed=1
    if (( ${#LOCAL_SIGN_ARGS} )); then
        local local_password
        local_password="$(security find-generic-password -s 'MacUtils Suite local signing keychain' \
            -a 'dev.anglerson.macutilssuite.signing' -w \
            "$HOME/Library/Keychains/login.keychain-db" 2>/dev/null)" || return 1
        security unlock-keychain -p "$local_password" "$LOCAL_KEYCHAIN" 2>/dev/null || return 1
    fi
    # A locked keychain still lists its identities but cannot sign with them,
    # and this one is locked after every reboot; unlock it before asking.
    if (( ! ${#LOCAL_SIGN_ARGS} )); then
        security unlock-keychain -p anglerson-signing \
            "$HOME/Library/Keychains/anglerson-signing.keychain-db" 2>/dev/null || true
    fi
    probe="$(mktemp)"
    cp /bin/echo "$probe"
    /usr/bin/codesign --force --strip-disallowed-xattrs "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$probe" \
        >/dev/null 2>&1 && signed=0
    rm -f "$probe"
    return $signed
}

# Test runs finish before bundle signing and need no access to the keychain.
if (( ! TEST && ${#LOCAL_SIGN_ARGS} )) && ! legacy_identity_installed; then
    print -u2 "Local signing keychain is unavailable. Unlock it in Keychain Access and retry."
    exit 1
fi

# Any build that lands in /Applications needs a stable signature, not just the
# Developer one: macOS ties Accessibility and Screen Recording grants to the
# exact binary hash, so an ad-hoc rebuild orphans them while System Settings
# keeps showing them as granted, and no new prompt ever appears. A plain
# --install strands them under the released bundle id, on the app the user
# actually relies on. When no identity is installed, create the stable local one
# up front instead of falling through to ad-hoc — setup-signing.sh is free,
# offline and idempotent. Gating on the install rather than the variant keeps
# this off CI, where neither ci.yml nor release.yml passes --install.
if (( DEV || INSTALL )) && (( ! TEST )) && [[ -z "$(developer_id_identity)" ]] \
    && ! legacy_identity_installed; then
    if (( ${#LOCAL_SIGN_ARGS} )); then
        print -u2 "Unlock $LOCAL_KEYCHAIN in Keychain Access and retry."
        exit 1
    fi
    echo "▸ No signing identity installed; creating the stable local one…"
    if ! ./Tools/setup-signing.sh; then
        echo "  ⚠ Tools/setup-signing.sh failed; signing ad-hoc instead." >&2
        echo "    Accessibility and Screen Recording grants will not survive rebuilds:" >&2
        echo "    System Settings will show them as granted while the app is not trusted." >&2
        echo "    After fixing the identity, clear the stale grant once with:" >&2
        echo "      tccutil reset Accessibility $APP_BUNDLE_ID" >&2
    fi
fi

codesign_with_timestamp_retry() {
    local attempt
    for attempt in 1 2 3; do
        if /usr/bin/codesign "$@"; then
            return 0
        fi
        if (( attempt < 3 )); then
            echo "  Developer ID signing failed; retrying ($((attempt + 1))/3)"
            sleep "$attempt"
        fi
    done
    return 1
}

write_swift_output_file_map() {
    local output_file="$1"
    local object_dir="$2"
    shift 2
    local source artifact

    {
        print -r -- "{"
        print -r -- "  \"\": {"
        print -r -- "    \"swift-dependencies\": \"$object_dir/master.swiftdeps\""
        print -r -- "  }"
        for source in "$@"; do
            artifact="${source//\//__}"
            artifact="${artifact%.swift}"
            print -r -- ","
            print -r -- "  \"$source\": {"
            print -r -- "    \"object\": \"$object_dir/$artifact.o\","
            print -r -- "    \"swift-dependencies\": \"$object_dir/$artifact.swiftdeps\""
            print -r -- "  }"
        done
        print -r -- "}"
    } > "$output_file"
}

sign_finder_new_file_extension() {
    local extension="$1/Contents/PlugIns/MacUtilsSuiteFinderNewFile.appex"
    local identity="$2"
    [[ -d "$extension" ]] || return 0
    local options=(--force --strip-disallowed-xattrs
        --entitlements "$extension/Contents/Resources/Signing.entitlements" --sign "$identity")
    if [[ "$identity" == "$LEGACY_IDENTITY" ]]; then options+=("${LOCAL_SIGN_ARGS[@]}"); fi
    if [[ "${3:-0}" == "1" ]]; then
        codesign_with_timestamp_retry "${options[@]}" --options runtime --timestamp "$extension"
    else
        /usr/bin/codesign "${options[@]}" "$extension"
    fi
    /usr/bin/codesign --verify --strict "$extension"
}

finalize_installed_bundle_after_child() {
    local bundle="$1"
    local helper="$bundle/Contents/Library/LaunchServices/$FAN_HELPER_ID"
    local adapter="$bundle/Contents/Frameworks/$NOW_PLAYING_ADAPTER"
    local devid
    devid="$(developer_id_identity)"

    echo "▸ Finalizing installed signature…"
    sleep 3
    if [[ -n "$devid" ]]; then
        sign_finder_new_file_extension "$bundle" "$devid" 1
        [[ -f "$helper" ]] && codesign_with_timestamp_retry --force --strip-disallowed-xattrs \
            --options runtime --timestamp --identifier "$FAN_HELPER_ID" --sign "$devid" "$helper"
        [[ -f "$adapter" ]] && codesign_with_timestamp_retry --force --strip-disallowed-xattrs \
            --options runtime --timestamp --identifier "$NOW_PLAYING_ADAPTER_ID" --sign "$devid" "$adapter"
        codesign_with_timestamp_retry --force --strip-disallowed-xattrs --options runtime --timestamp \
            --entitlements "$bundle/Contents/Resources/Signing.entitlements" --sign "$devid" "$bundle"
    elif legacy_identity_installed; then
        sign_finder_new_file_extension "$bundle" "$LEGACY_IDENTITY"
        [[ -f "$helper" ]] && /usr/bin/codesign --force --strip-disallowed-xattrs \
            --identifier "$FAN_HELPER_ID" "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$helper"
        [[ -f "$adapter" ]] && /usr/bin/codesign --force --strip-disallowed-xattrs \
            --identifier "$NOW_PLAYING_ADAPTER_ID" "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$adapter"
        /usr/bin/codesign --force --strip-disallowed-xattrs "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$bundle"
    else
        sign_finder_new_file_extension "$bundle" -
        [[ -f "$helper" ]] && /usr/bin/codesign --force --strip-disallowed-xattrs \
            --identifier "$FAN_HELPER_ID" --sign - "$helper"
        [[ -f "$adapter" ]] && /usr/bin/codesign --force --strip-disallowed-xattrs \
            --identifier "$NOW_PLAYING_ADAPTER_ID" --sign - "$adapter"
        /usr/bin/codesign --force --strip-disallowed-xattrs --sign - "$bundle"
    fi
    [[ -f "$helper" ]] && /usr/bin/codesign --verify --strict "$helper"
    [[ -f "$adapter" ]] && /usr/bin/codesign --verify --strict "$adapter"
    /usr/bin/codesign --verify --deep --strict "$bundle"
    echo "✓ Signature ready: $bundle"
}

if (( INSTALL && ! TEST )) && [[ "${MACUTILSSUITE_INSTALL_CHILD:-0}" != "1" ]]; then
    MACUTILSSUITE_INSTALL_CHILD=1 "$0" "$@"
    child_status=$?
    if (( child_status != 0 )); then
        exit "$child_status"
    fi
    finalize_installed_bundle_after_child "/Applications/$APP_NAME.app"
    exit 0
fi

# Prefer the macOS 26 SDK when present: the 27 SDK turns SwiftUI property wrappers
# into macros (SwiftUIMacros plugin) that the Command Line Tools cannot load yet.
PINNED_SDK="/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk"
if [[ -n "${DEVELOPER_DIR:-}" ]]; then
    SDK="$(xcrun --show-sdk-path)"
elif [[ -d "$PINNED_SDK" ]]; then
    SDK="$PINNED_SDK"
else
    SDK="$(xcrun --show-sdk-path)"
fi
SDK_COMPAT_FLAGS=()
VM_STATISTICS_COMPAT_FLAGS=(-I Sources/VMStatisticsCompat)
HID_EVENT_SYSTEM_FLAGS=(-I Sources/HIDEventSystem)
CORE_AUDIO_TAP_FLAGS=(-I Sources/CoreAudioTapCompat)
GIF_CODEC_FLAGS=(-I Sources/RecorderGIFCodec)
GIF_CODEC_OBJECTS=(build/objects/recorder-gif-codec/RecorderGIFCodec.o
                   build/objects/recorder-gif-codec/cgif_raw.o)
if [[ "$SDK" == "$PINNED_SDK" ]]; then
    # Swift 6.4 can read the SDK 26 interfaces when given their compiler version.
    SDK_COMPAT_FLAGS=(-Xfrontend -interface-compiler-version -Xfrontend 6.3.2)
fi

# The defaults migrations under test need a real UserDefaults suite, and every
# suite leaves an empty plist in ~/Library/Preferences. The tests already clear
# the domains, but cfprefsd writes the emptied file back out around the time the
# process that owned it exits, so only a caller that outlives the run can remove
# them. `PreferenceNamespaceTests` scans every compiled Swift test file against
# these namespaces, which keeps this sweep complete without a second list.
discard_test_preferences() {
    local preferences="${1:-$HOME/Library/Preferences}" name attempt
    local survivors=0 quiet_passes=0
    # cfprefsd can recreate an emptied domain after the first removal. Require
    # two quiet checks, but keep a hard limit so persistent failures still fail CI.
    for attempt in {1..10}; do
        for name in "vorss.tests." "dev.anglerson.macutilssuite.tests."; do
            rm -f "$preferences"/$name*.plist(N)
        done
        rm -f "$preferences/metrics-tests.plist"
        sleep 0.2
        survivors=$(find "$preferences" -maxdepth 1 \
            \( -name "vorss.tests.*.plist" -o -name "dev.anglerson.macutilssuite.tests.*.plist" \
               -o -name "metrics-tests.plist" \) 2>/dev/null | wc -l | tr -d ' ')
        if [[ "$survivors" == "0" ]]; then
            quiet_passes=$((quiet_passes + 1))
            if (( quiet_passes == 2 )); then return 0; fi
        else
            quiet_passes=0
        fi
    done
    echo "✗ test preferences did not settle in $preferences ($survivors remaining)" >&2
    return 1
}

# Standalone automated tests: pure contracts plus isolated disk, subprocess,
# keyboard-data and media fixtures. No application windows or device capture.
mkdir -p build/objects/recorder-gif-codec
xcrun clang -O3 -std=c99 -target "$TARGET" -isysroot "$SDK" \
    -c Sources/RecorderGIFCodec/RecorderGIFCodec.c -o "$GIF_CODEC_OBJECTS[1]"
xcrun clang -O3 -std=c99 -target "$TARGET" -isysroot "$SDK" \
    -c Sources/RecorderGIFCodec/vendor/cgif/cgif_raw.c -o "$GIF_CODEC_OBJECTS[2]"

if (( TEST )); then
    python3 Tests/generate_sources.py
    TEST_OBJECT_DIR="build/objects/tests$OBJECT_SUFFIX"
    mkdir -p "$TEST_OBJECT_DIR"
    TEST_SOURCES=(
        Sources/MacUtilsSuite/Services/Media/MediaSupport.swift
        Sources/MacUtilsSuite/Services/EventTapSupport.swift
        Sources/MacUtilsSuite/Services/MainThreadGate.swift
        Sources/MacUtilsSuite/Services/MainHandledTap.swift
        Sources/MacUtilsSuite/Services/EventTap.swift
        Sources/MacUtilsSuite/Core/QuitProtectionSupport.swift
        Sources/MacUtilsSuite/Core/QuitProtectionStrings.swift
        Sources/MacUtilsSuite/Core/CalendarPermissionReader.swift
        Sources/MacUtilsSuite/Core/Defaults.swift
        Sources/MacUtilsSuite/Core/CloudSharing.swift
        Sources/MacUtilsSuite/Core/CodeSigner.swift
        Sources/MacUtilsSuite/Core/DefaultsChangeObserver.swift
        Sources/MacUtilsSuite/Core/NotchStrings.swift
        Sources/MacUtilsSuite/Core/NotchTourStrings.swift
        Sources/MacUtilsSuite/Core/NotchEditorStrings.swift
        Sources/MacUtilsSuite/UI/Settings/NotchSettingsTabRow.swift
        Sources/MacUtilsSuite/Core/NotchActivityStrings.swift
        Sources/MacUtilsSuite/Services/Notch/NotchTimerSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchAppFullscreen.swift
        Sources/MacUtilsSuite/Services/Notch/NotchTimerAlert.swift
        Sources/MacUtilsSuite/UI/Notch/NotchIslandAlert.swift
        Sources/MacUtilsSuite/Services/Notch/NotchAccessorySupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchAccessoryConnectionMonitor.swift
        Sources/MacUtilsSuite/Services/QuickTools/CameraPreviewSupport.swift
        Sources/MacUtilsSuite/Core/NotchMusicExtrasStrings.swift
        Sources/MacUtilsSuite/Core/NotchClipboardSizeStrings.swift
        Sources/MacUtilsSuite/Services/Notch/NotchLyricsSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchQueueSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchPreferredPlayer.swift
        Sources/MacUtilsSuite/Services/Notch/MiniPlayerSupport.swift
        Sources/MacUtilsSuite/Core/NotchFilesStrings.swift
        Sources/MacUtilsSuite/Core/NotchWatchStrings.swift
        Sources/MacUtilsSuite/Services/Notch/NotchWatchSupport.swift
        Sources/MacUtilsSuite/Core/NotchMascotStrings.swift
        Sources/MacUtilsSuite/Core/NotchMiniPlayerStrings.swift
        Sources/MacUtilsSuite/Services/Notch/NotchMascotSupport.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarDropletMotion.swift
        Sources/MacUtilsSuite/Services/Notch/NotchFileToolsSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchDownloadSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchDownloadProgressObserver.swift
        Sources/MacUtilsSuite/Core/NotchCalendarStrings.swift
        Sources/MacUtilsSuite/Core/NotchNotificationStrings.swift
        Sources/MacUtilsSuite/Core/NotchGestureStrings.swift
        Sources/MacUtilsSuite/Core/NotchAgentStrings.swift
        Sources/MacUtilsSuite/Core/CodexAccountStrings.swift
        Sources/MacUtilsSuite/Core/ClaudeAccountStrings.swift
        Sources/MacUtilsSuite/Services/Notch/NotchAgentSupport.swift
        Sources/MacUtilsSuite/Core/NotchLockScreenStrings.swift
        Sources/MacUtilsSuite/Services/Notch/NotchLockScreenSupport.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentUsageModels.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentPricing.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentLogObject.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentLogParser.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/AgentHarnessReader.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/ClaudeReader.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/CodexReader.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/OpenCodeReader.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/CopilotReader.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/CursorReader.swift
        Sources/MacUtilsSuite/Services/AgentUsage/Harness/CursorTranscriptAccess.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentUsageSummary.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentUsageStore.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentUsageArchive.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentClaudeAppUsage.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentCLIConversation.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentClaudeServer.swift
        Sources/MacUtilsSuite/Services/AgentUsage/ClaudeAccountProfile.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentCodexServer.swift
        Sources/MacUtilsSuite/Services/AgentUsage/CodexAccountLimits.swift
        Sources/MacUtilsSuite/Services/AgentUsage/CodexProfileLimitsService.swift
        Sources/MacUtilsSuite/Services/AgentUsage/AgentOpenCodeReader.swift
        Sources/MacUtilsSuite/Services/Notch/NotchGestureSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchSectionPaging.swift
        Sources/MacUtilsSuite/Services/Notch/NotchSliderEditing.swift
        Sources/MacUtilsSuite/Services/Notch/NotchNotificationSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchNotificationReaderCore.swift
        Sources/MacUtilsSuite/Services/Notch/NotchCalendarSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchKeepAwakeSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchPowerSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchMenuBarSpace.swift
        Sources/MacUtilsSuite/Services/Notch/NotchAudioLevelSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchVolumeKeyGate.swift
        Sources/MacUtilsSuite/Services/Notch/NotchMusicSupport.swift
        Sources/MacUtilsSuite/UI/Notch/NotchDecorativeClock.swift
        Sources/MacUtilsSuite/Services/Notch/NotchBrowserArtworkSupport.swift
        Sources/MacUtilsSuite/UI/Notch/NotchEqualizerBars.swift
        Sources/MacUtilsSuite/UI/Notch/NotchScrollEdgeFade.swift
        Sources/MacUtilsSuite/UI/Notch/NotchAgentComponents.swift
        Sources/MacUtilsSuite/UI/Notch/NotchAgentAnimationView.swift
        Sources/MacUtilsSuite/UI/WindowVisibilityReader.swift
        Sources/MacUtilsSuite/Services/Notch/NotchMusicAutomationSupport.swift
        Sources/MacUtilsSuite/Services/Notch/NotchMusicAutomation.swift
        Sources/MacUtilsSuite/Services/Notch/NotchPlaybackSource.swift
        Sources/MacUtilsSuite/Services/Notch/NotchPlaybackCommand.swift
        Sources/MacUtilsSuite/Services/Notch/NotchMusicCommandWriter.swift
        Sources/MacUtilsSuite/Core/FeatureCatalog.swift
        Sources/MacUtilsSuite/Core/FeaturePresets.swift
        Sources/MacUtilsSuite/Core/FeatureHubStrings.swift
        Sources/MacUtilsSuite/Core/MixerScreenSharingStrings.swift
        Sources/MacUtilsSuite/Core/ShortcutSettingsStrings.swift
        Sources/MacUtilsSuite/Core/SwitcherShortcutStrings.swift
        Sources/MacUtilsSuite/Core/SettingsBackupSupport.swift
        Sources/MacUtilsSuite/Core/SettingsCloudBackupSupport.swift
        Sources/MacUtilsSuite/Core/BackupStrings.swift
        Sources/MacUtilsSuite/Core/SnippetStrings.swift
        Sources/MacUtilsSuite/Core/AlertSoundStrings.swift
        Sources/MacUtilsSuite/Core/BrightnessStrings.swift
        Sources/MacUtilsSuite/Core/MediaImageStrings.swift
        Sources/MacUtilsSuite/Core/QuickToggleStrings.swift
        Sources/MacUtilsSuite/Core/ScreenshotStrings.swift
        Sources/MacUtilsSuite/Core/CaptureMenuStrings.swift
        Sources/MacUtilsSuite/Core/RecentCaptureStrings.swift
        Sources/MacUtilsSuite/Core/RecorderStrings.swift
        Sources/MacUtilsSuite/Core/RecorderShareStrings.swift
        Sources/MacUtilsSuite/Core/CameraPreviewStrings.swift
        Sources/MacUtilsSuite/Core/WallpaperStrings.swift
        Sources/MacUtilsSuite/Services/Wallpaper/WallpaperSupport.swift
        Sources/MacUtilsSuite/UI/MenuPanel/WallpaperThumbnailView.swift
        Sources/MacUtilsSuite/Core/ScratchpadStrings.swift
        Sources/MacUtilsSuite/Core/FinderRenameStrings.swift
        Sources/MacUtilsSuite/Core/FinderNewFileStrings.swift
        Sources/MacUtilsSuite/Core/FinderTweaksStrings.swift
        Sources/MacUtilsSuite/Core/NightShiftStrings.swift
        Sources/MacUtilsSuite/Core/DisplayResolutionStrings.swift
        Sources/MacUtilsSuite/Core/SystemCaptureStrings.swift
        Sources/MacUtilsSuite/Core/MenuBarControlsStrings.swift
        Sources/MacUtilsSuite/Core/WindowOverviewStrings.swift
        Sources/MacUtilsSuite/Core/FocusModesStrings.swift
        Sources/MacUtilsSuite/Core/PresentationModeStrings.swift
        Sources/MacUtilsSuite/Core/ScreenTranslateStrings.swift
        Sources/MacUtilsSuite/Core/FloatingWindowStrings.swift
        Sources/MacUtilsSuite/Core/ShortcutCheatsheetStrings.swift
        Sources/MacUtilsSuite/Core/ScreenRulerStrings.swift
        Sources/MacUtilsSuite/Core/BreaksStrings.swift
        Sources/MacUtilsSuite/Core/MemoryReliefStrings.swift
        Sources/MacUtilsSuite/Core/MenuBarHiderStrings.swift
        Sources/MacUtilsSuite/Core/FinderNewFileSupport.swift
        Sources/FinderNewFileExtension/FinderNewFileExtension.swift
        Sources/MacUtilsSuite/Services/Finder/FinderNewFileCreator.swift
        Sources/MacUtilsSuite/Core/CommandBarStrings.swift
        Sources/MacUtilsSuite/Core/FeedbackStrings.swift
        Sources/MacUtilsSuite/Core/RadialMenuStrings.swift
        Sources/MacUtilsSuite/Core/MenuBarAppearanceStrings.swift
        Sources/MacUtilsSuite/Core/AppAppearance.swift
        Sources/MacUtilsSuite/Core/AppearanceStrings.swift
        Sources/MacUtilsSuite/Core/GeneralSettingsStrings.swift
        Sources/MacUtilsSuite/Core/SettingsPageStrings.swift
        Sources/MacUtilsSuite/Core/BatteryTimeStrings.swift
        Sources/MacUtilsSuite/Core/CPUCoreStrings.swift
        Sources/MacUtilsSuite/Core/MonitorLayoutStrings.swift
        Sources/MacUtilsSuite/Core/KeepAwakeStrings.swift
        Sources/MacUtilsSuite/Core/BluetoothSleepStrings.swift
        Sources/MacUtilsSuite/Core/PermissionGuideStrings.swift
        Sources/MacUtilsSuite/Core/PermissionSupport.swift
        Sources/MacUtilsSuite/Core/FanControlStrings.swift
        Sources/MacUtilsSuite/Core/ConnectedDevicesStrings.swift
        Sources/MacUtilsSuite/Services/FanControl/FanControlSupport.swift
        Sources/MacUtilsSuite/Services/FanControl/FanControlResumeSupport.swift
        Sources/MacUtilsSuite/Services/Snippets/TextSnippetSupport.swift
        Sources/MacUtilsSuite/Services/RadialMenu/RadialMenuSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScratchpadSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScratchpadStore.swift
        Sources/MacUtilsSuite/Services/KillProcess/KillProcessSupport.swift
        Sources/MacUtilsSuite/Services/MemoryRelief/MemoryReliefSupport.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderSupport.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderSampleTiming.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderWriter.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderCaptureEngine.swift
        Sources/MacUtilsSuite/Core/RecorderExportStrings.swift
        Sources/MacUtilsSuite/Core/RecorderExportFormatStrings.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderComposer.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderComposerPlan.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderCursorSprite.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderTextRenderer.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderImageRenderer.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderExporter.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderGIFClipboard.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderGIFWriter.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderFastGIFWriter.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderGIFWorkspace.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderComposition.swift
        Sources/MacUtilsSuite/Services/Recorder/RecordingSharingSupport.swift
        Sources/MacUtilsSuite/Services/PrivateFileStore.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderTakeStore.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderPresetImageStore.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderMotion.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderPointerTrack.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderTypingTrack.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderTimeline.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderTextOverlay.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderImageOverlay.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderBlurRegion.swift
        Sources/MacUtilsSuite/Services/Recorder/RecorderEditDocument.swift
        Sources/MacUtilsSuite/Core/AppInfo.swift
        Sources/MacUtilsSuite/Core/GlobalShortcut.swift
        Sources/MacUtilsSuite/Core/SymbolicHotKeys.swift
        Sources/MacUtilsSuite/Services/SystemShortcutTakeoverSupport.swift
        Sources/MacUtilsSuite/Core/Localization.swift
        Sources/MacUtilsSuite/Core/Localizations/Strings+*.swift
        Sources/MacUtilsSuite/Core/FeatureStrings.swift
        Sources/MacUtilsSuite/Core/KillProcessStrings.swift
        Sources/MacUtilsSuite/Core/PortManagerStrings.swift
        Sources/MacUtilsSuite/Core/WhatsAppDownloadStrings.swift
        Sources/MacUtilsSuite/Core/WhatsAppOrganizerStrings.swift
        Sources/MacUtilsSuite/Core/ReleaseNotes.swift
        Sources/MacUtilsSuite/Core/ReleaseDigest.swift
        Sources/MacUtilsSuite/Core/ReleaseChangeAliases.swift
        Sources/MacUtilsSuite/Core/WhatsNewStrings.swift
        Sources/MacUtilsSuite/Core/URLCleaning.swift
        Sources/MacUtilsSuite/Services/URLCleanerLinkMetadata.swift
        Sources/MacUtilsSuite/Services/GeneralPasteboardAccess.swift
        Sources/MacUtilsSuite/Services/Clipboard/ClipboardHistoryWrite.swift
        Sources/MacUtilsSuite/Services/Audio/AirPlayRouteManager.swift
        Sources/MacUtilsSuite/Services/Audio/MixerRoutingSupport.swift
        Sources/MacUtilsSuite/Services/Audio/MusicLaunchSupport.swift
        Sources/MacUtilsSuite/Services/Bluetooth/BluetoothSleepSupport.swift
        Sources/MacUtilsSuite/UI/MenuPanel/MixerPercentNativeTextField.swift
        Sources/MacUtilsSuite/UI/MenuPanel/MixerAppDragSource.swift
        Sources/MacUtilsSuite/Services/Audio/BoostLimiter.swift
        Sources/MacUtilsSuite/Services/Audio/MixerRender.swift
        Sources/MacUtilsSuite/Services/Audio/PreciseVolumeRollerSupport.swift
        Sources/MacUtilsSuite/Services/DockPreview/DockPreviewSupport.swift
        Sources/MacUtilsSuite/Services/DockPreview/DockAutohideHold.swift
        Sources/MacUtilsSuite/Services/SpacesOrder/SpacesOrderHold.swift
        Sources/MacUtilsSuite/Services/Homebrew/HomebrewSupport.swift
        Sources/MacUtilsSuite/Services/Homebrew/HomebrewEnvironment.swift
        Sources/MacUtilsSuite/Services/Homebrew/HomebrewManager.swift
        Sources/MacUtilsSuite/UI/MenuPanel/PanelHomebrewFilterPicker.swift
        Sources/MacUtilsSuite/UI/HomebrewOperationStatusView.swift
        Sources/MacUtilsSuite/Services/AppUpdates/AppUpdatesSupport.swift
        Sources/MacUtilsSuite/Services/AppUpdates/AppUpdateFeedSupport.swift
        Sources/MacUtilsSuite/Core/AppUpdateStrings.swift
        Sources/MacUtilsSuite/Core/DiskImageInstallerStrings.swift
        Sources/MacUtilsSuite/Services/DiskImageInstaller/DiskImageInstallerSupport.swift
        Sources/MacUtilsSuite/UI/NonModalAlert.swift
        Sources/MacUtilsSuite/Services/Clipboard/ClipboardHistorySupport.swift
        Sources/MacUtilsSuite/Services/ThumbnailCache.swift
        Sources/MacUtilsSuite/Core/ColorValue.swift
        Sources/MacUtilsSuite/Services/Clipboard/ClipboardAutoClearSupport.swift
        Sources/MacUtilsSuite/Services/AutoQuit/AutoQuitSupport.swift
        Sources/MacUtilsSuite/Core/AutoQuitDockAppsStrings.swift
        Sources/MacUtilsSuite/Services/Shelf/ShelfSupport.swift
        Sources/MacUtilsSuite/Services/Shelf/ShelfFilePromiseTransfer.swift
        Sources/MacUtilsSuite/Core/ShelfPromiseDeliveryStrings.swift
        Sources/MacUtilsSuite/Services/Finder/FinderRenameSupport.swift
        Sources/MacUtilsSuite/Services/Update/UpdateInstallerSupport.swift
        Sources/MacUtilsSuite/Services/Update/UpdateServiceSupport.swift
        Sources/MacUtilsSuite/Services/InstalledApps.swift
        Sources/MacUtilsSuite/Services/LaunchAtLoginSupport.swift
        Sources/MacUtilsSuite/UI/Settings/SettingsSearchSupport.swift
        Sources/MacUtilsSuite/UI/Settings/SettingsSidebarSupport.swift
        Sources/MacUtilsSuite/UI/Settings/FeatureVisibilitySupport.swift
        Sources/MacUtilsSuite/UI/Onboarding/WhatsNewSupport.swift
        Sources/MacUtilsSuite/UI/Settings/SettingsWindow.swift
        Sources/MacUtilsSuite/Core/SettingsNavigationStrings.swift
        Sources/MacUtilsSuite/App/MenuBarSpacingSupport.swift
        Sources/MacUtilsSuite/App/MenuBarAllowanceSupport.swift
        Sources/MacUtilsSuite/App/ReopenRequestSupport.swift
        Sources/MacUtilsSuite/App/StatusItemAnchorSupport.swift
        Sources/MacUtilsSuite/Services/DockClick/DockClickSupport.swift
        Sources/MacUtilsSuite/Services/Finder/CutPasteProgressSupport.swift
        Sources/MacUtilsSuite/Services/Finder/CutPastePrivilegeSupport.swift
        Sources/MacUtilsSuite/Services/Finder/FinderCutPasteKeySupport.swift
        Sources/MacUtilsSuite/Services/Finder/FinderPasteImageSupport.swift
        Sources/MacUtilsSuite/Services/MiddleClick/MiddleClickSupport.swift
        Sources/MacUtilsSuite/Services/MouseNavigation/MouseNavigationSupport.swift
        Sources/MacUtilsSuite/Services/MouseNavigation/MouseNavigationKeys.swift
        Sources/MacUtilsSuite/Services/MouseButtons/MouseButtonShortcutSupport.swift
        Sources/MacUtilsSuite/Services/MouseButtons/MouseButtonAction.swift
        Sources/MacUtilsSuite/Services/KeyRemap/KeyRemapSupport.swift
        Sources/MacUtilsSuite/Core/MouseActionStrings.swift
        Sources/MacUtilsSuite/Services/MouseButtons/MouseHIDSupport.swift
        Sources/MacUtilsSuite/Services/MouseButtons/MouseSpacesGestureSupport.swift
        Sources/MacUtilsSuite/Services/MouseClickDebounce/MouseClickDebounceSupport.swift
        Sources/MacUtilsSuite/Services/MouseExceptions/MouseAppExceptionSupport.swift
        Sources/MacUtilsSuite/Services/MouseExceptions/MouseAppExceptions.swift
        Sources/MacUtilsSuite/Services/WindowServerSupport.swift
        Sources/MacUtilsSuite/Services/WindowMaximizerSupport.swift
        Sources/MacUtilsSuite/Core/MouseButtonStrings.swift
        Sources/MacUtilsSuite/Core/MouseClickDebounceStrings.swift
        Sources/MacUtilsSuite/Core/MouseExceptionStrings.swift
        Sources/MacUtilsSuite/Core/ClipboardIgnoredAppsStrings.swift
        Sources/MacUtilsSuite/Core/ClipboardRetentionStrings.swift
        Sources/MacUtilsSuite/Core/WindowLayoutIgnoredAppsStrings.swift
        Sources/MacUtilsSuite/Services/WindowLayout/WindowLayoutIgnoredApps.swift
        Sources/MacUtilsSuite/Core/WindowPreviewExclusionStrings.swift
        Sources/MacUtilsSuite/Core/WindowMaximizerExclusionStrings.swift
        Sources/MacUtilsSuite/Core/DiskExclusionStrings.swift
        Sources/MacUtilsSuite/Core/SwitcherAppRulesStrings.swift
        Sources/MacUtilsSuite/Services/QuickTools/QuickToolsSupport.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarSupport.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarPreferences.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarUnitCatalog.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarExpressions.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarCalculator.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarColors.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarEmoji.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarLinks.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarDates.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarRowShortcuts.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarSystemSettingsSupport.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarFileSearchSupport.swift
        Sources/MacUtilsSuite/Services/CommandBar/CommandBarQueryMemory.swift
        Sources/MacUtilsSuite/Services/SpotlightNamesSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/MicMuteSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/QuickTogglesSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotCapturePolicy.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotCanvasSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotImageImport.swift
        Sources/MacUtilsSuite/Services/Media/MediaImageProcessing.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotImageFile.swift
        Sources/MacUtilsSuite/UI/Settings/ScreenCaptureToolPicker.swift
        Sources/MacUtilsSuite/UI/Settings/MonitorToken.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotRenderer.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotImageLayerRendering.swift
        Sources/MacUtilsSuite/Services/QuickTools/RecentCaptureStore.swift
        Sources/MacUtilsSuite/Services/QuickTools/ScreenshotSharingSupport.swift
        Sources/MacUtilsSuite/Services/QuickTools/WindowActivationPolicy.swift
        Sources/MacUtilsSuite/Services/KeyboardDebounce/KeyboardDebounceSupport.swift
        Sources/MacUtilsSuite/Services/SuperKey/SuperKeySupport.swift
        Sources/MacUtilsSuite/Services/SuperKey/SuperKeyMappingGuard.swift
        Sources/MacUtilsSuite/Core/SuperKeyStrings.swift
        Sources/MacUtilsSuite/Core/KeyRemapStrings.swift
        Sources/MacUtilsSuite/Core/MouseHIDStrings.swift
        Sources/MacUtilsSuite/Core/MouseLinearSpeedStrings.swift
        Sources/MacUtilsSuite/Core/MonitorExtraStrings.swift
        Sources/MacUtilsSuite/Core/CPUTemperatureMode.swift
        Sources/MacUtilsSuite/Core/InputSourceSelection.swift
        Sources/MacUtilsSuite/Services/SessionActivity.swift
        Sources/MacUtilsSuite/Services/SessionActivitySupport.swift
        Sources/MacUtilsSuite/Services/EventTimestamp.swift
        Sources/MacUtilsSuite/Services/OwnKeyEvent.swift
        Sources/MacUtilsSuite/Services/ScrollWheelSupport.swift
        Sources/MacUtilsSuite/Services/HorizontalWheelScrolling.swift
        Sources/MacUtilsSuite/UI/DragSelectionWheel.swift
        Sources/MacUtilsSuite/Services/SmoothScrollSupport.swift
        Sources/MacUtilsSuite/Services/MouseAcceleration/MouseAccelerationSupport.swift
        Sources/MacUtilsSuite/Services/MouseAcceleration/MouseSensitivitySupport.swift
        Sources/MacUtilsSuite/Services/FocusFollowsMouse/FocusFollowsMouseSupport.swift
        Sources/MacUtilsSuite/Services/AssistiveKeyboard.swift
        Sources/MacUtilsSuite/Services/Switcher/SwitcherModels.swift
        Sources/MacUtilsSuite/Services/Switcher/WindowServerCaptureQueue.swift
        Sources/MacUtilsSuite/Services/Switcher/SwitcherSupport.swift
        Sources/MacUtilsSuite/Services/Switcher/SwitcherExclusiveFullscreenWatch.swift
        Sources/MacUtilsSuite/Services/Switcher/SpaceHopSupport.swift
        Sources/MacUtilsSuite/Services/Switcher/WindowUseOrder.swift
        Sources/MacUtilsSuite/Services/Switcher/SwitcherFocusBurst.swift
        Sources/MacUtilsSuite/Services/Switcher/WindowEnumeratorAccessibilityPrefetch.swift
        Sources/MacUtilsSuite/Services/Metrics/MetricFormat.swift
        Sources/MacUtilsSuite/Services/Metrics/VMStatisticsDecoder.swift
        Sources/MacUtilsSuite/Services/KeepAwakeAutomationSupport.swift
        Sources/MacUtilsSuite/Services/SudoersSupport.swift
        Sources/MacUtilsSuite/Services/Metrics/BatteryTimeSupport.swift
        Sources/MacUtilsSuite/Services/Metrics/BatteryPowerSupport.swift
        Sources/MacUtilsSuite/Services/BoundedProcessRunner.swift
        Sources/MacUtilsSuite/Services/DetachedProcess.swift
        Sources/MacUtilsSuite/Services/ShellSupport.swift
        Sources/MacUtilsSuite/Services/PortManager/PortManagerSupport.swift
        Sources/MacUtilsSuite/Services/Metrics/NetworkProcessSupport.swift
        Sources/MacUtilsSuite/Services/Metrics/NetworkSampler.swift
        Sources/MacUtilsSuite/Services/Metrics/NetworkAddressService.swift
        Sources/MacUtilsSuite/Services/Metrics/SpeedTest.swift
        Sources/MacUtilsSuite/Services/Metrics/PeripheralBatterySampler.swift
        Sources/MacUtilsSuite/Services/Metrics/PeripheralBatterySupport.swift
        Sources/MacUtilsSuite/Services/Metrics/DiskSupport.swift
        Sources/MacUtilsSuite/Services/Metrics/MonitorSamplingPolicy.swift
        Sources/MacUtilsSuite/Services/Metrics/USBDeviceSampler.swift
        Sources/MacUtilsSuite/Services/Metrics/CPUCoreSampler.swift
        Sources/MacUtilsSuite/Services/Metrics/MaxCapacityProbe.swift
        Sources/MacUtilsSuite/Services/Metrics/TemperatureSensorSelector.swift
        Sources/MacUtilsSuite/Services/Metrics/SustainedAlertGate.swift
        Sources/MacUtilsSuite/Services/WindowLayout/WindowLayoutSupport.swift
        Sources/MacUtilsSuite/Services/WindowLayout/WindowOrganizerLayouts.swift
        Sources/MacUtilsSuite/Services/ExtraTools/ExtraToolsSupport.swift
        Sources/MacUtilsSuite/Services/WindowLayout/WindowStageManagerSupport.swift
        Sources/MacUtilsSuite/Core/WindowStageManagerStrings.swift
        Sources/MacUtilsSuite/Core/WindowEdgeSnapRestoreStrings.swift
        Sources/MacUtilsSuite/Services/WindowLayout/WindowGestureSupport.swift
        Sources/MacUtilsSuite/Core/WindowDirectionalStrings.swift
        Sources/MacUtilsSuite/Core/PointerDisplayStrings.swift
        Sources/MacUtilsSuite/Core/GraphScaleStrings.swift
        Sources/MacUtilsSuite/Core/NotchLowBatteryStrings.swift
        Sources/MacUtilsSuite/Core/NotchQuickActionStrings.swift
        Sources/MacUtilsSuite/Services/CleaningMode/CleaningUnlockCounter.swift
        Sources/MacUtilsSuite/Services/CleaningMode/CleaningMouseReleaseGate.swift
        Sources/MacUtilsSuite/Services/Display/ExtraBrightnessSupport.swift
        Sources/MacUtilsSuite/Services/Display/BrightnessSupport.swift
        Sources/MacUtilsSuite/Services/Display/MonitorVolumeKeySettings.swift
        Sources/MacUtilsSuite/Services/Display/LidDimmingSupport.swift
        Sources/MacUtilsSuite/Services/Cleaner/CleanerSupport.swift
        Sources/MacUtilsSuite/Services/Cleaner/CleanerPolicy.swift
        Sources/MacUtilsSuite/Services/Cleaner/CleanerSchedule.swift
        Sources/MacUtilsSuite/Services/Uninstall/UninstallerSupport.swift
        Sources/MacUtilsSuite/Services/ManagedDownloads/WhatsAppDownloadSupport.swift
        Sources/MacUtilsSuite/Core/SecureInputSupport.swift
        Tests/*.swift
        build/generated-tests/*.swift
    )
    TEST_OUTPUT_FILE_MAP="$TEST_OBJECT_DIR/output-file-map.json"
    write_swift_output_file_map "$TEST_OUTPUT_FILE_MAP" "$TEST_OBJECT_DIR" "${TEST_SOURCES[@]}"
    echo "▸ Building & running tests against $(basename "$SDK")…"
    swiftc -Onone -incremental -enable-batch-mode -j "$BUILD_JOBS" \
        -module-name MacUtilsSuiteTests -D CLOUD_SHARING_TESTS -output-file-map "$TEST_OUTPUT_FILE_MAP" \
        -target "$TARGET" -sdk "$SDK" "${SDK_COMPAT_FLAGS[@]}" \
        "${VM_STATISTICS_COMPAT_FLAGS[@]}" "${HID_EVENT_SYSTEM_FLAGS[@]}" \
        "${CORE_AUDIO_TAP_FLAGS[@]}" "${GIF_CODEC_FLAGS[@]}" \
        "${TEST_SOURCES[@]}" "${GIF_CODEC_OBJECTS[@]}" -o build/metrics-tests
    test_status=0
    ./build/metrics-tests "${TEST_ARGS[@]}" || test_status=$?
    if (( ${#TEST_ARGS} == 0 )); then
        ./Tests/PreferenceCleanupTests.sh || test_status=1
        ./Tests/UninstallSpacesTests.sh || test_status=1
        ./Tests/FinderExtensionUninstallTests.sh || test_status=1
        ./Tests/DeveloperInstallIsolationTests.sh || test_status=1
    fi
    discard_test_preferences || test_status=1
    exit $test_status
fi

echo "▸ Compiling ($BUILD_CONFIGURATION) against $(basename "$SDK")…"
APP_SOURCES=(Sources/MacUtilsSuite/**/*.swift)
if (( ! DEV )); then
    # A release starts from an empty build directory, so nothing an earlier
    # build left behind (an old icon catalog, a staged bundle) can reach it.
    # Only the compiler's incremental records stay: they rebuild whatever
    # changed since, and a fresh checkout has none.
    find build -mindepth 1 -maxdepth 1 ! -name objects -exec rm -rf {} + 2>/dev/null || true
fi
APP_OBJECT_DIR="build/objects/$EXECUTABLE$OBJECT_SUFFIX"
mkdir -p build "$APP_OBJECT_DIR"
APP_OUTPUT_FILE_MAP="$APP_OBJECT_DIR/output-file-map.json"
write_swift_output_file_map "$APP_OUTPUT_FILE_MAP" "$APP_OBJECT_DIR" "${APP_SOURCES[@]}"
# Without -j the driver compiles one file at a time, and without batch mode
# each file's compiler parses the whole module again: a clean release took a
# quarter of an hour. Batches share that work and run on every core, and the
# optimization stays per file, as before.
# Translate from screen uses the on-device translation that macOS 15 brought;
# a weak link keeps the app opening on macOS 14, where the tool says so instead.
WEAK_FRAMEWORK_FLAGS=(-Xlinker -weak_framework -Xlinker Translation)
LINK_SIZE_FLAGS=()
(( DEV )) || LINK_SIZE_FLAGS=(-Xlinker -dead_strip)
swiftc "${APP_OPTIMIZATION_FLAGS[@]}" -incremental -enable-batch-mode -j "$BUILD_JOBS" \
    -output-file-map "$APP_OUTPUT_FILE_MAP" "${WEAK_FRAMEWORK_FLAGS[@]}" "${LINK_SIZE_FLAGS[@]}" \
    -target "$TARGET" -sdk "$SDK" "${SDK_COMPAT_FLAGS[@]}" "${VM_STATISTICS_COMPAT_FLAGS[@]}" "${HID_EVENT_SYSTEM_FLAGS[@]}" \
    "${CORE_AUDIO_TAP_FLAGS[@]}" "${GIF_CODEC_FLAGS[@]}" \
    "${BUILD_VARIANT_FLAGS[@]}" \
    "${APP_SOURCES[@]}" "${GIF_CODEC_OBJECTS[@]}" -o "build/$EXECUTABLE"
xcrun dyld_info -imports "build/$EXECUTABLE" | awk -f Tests/AudioTapImports.awk
if (( ! DEV )); then
    # More than half of the executable was the names of its own functions,
    # which only a debugger reads. The full copy stays in build/symbols, to
    # put names back on a crash report from this exact build.
    mkdir -p build/symbols
    cp "build/$EXECUTABLE" "build/symbols/$EXECUTABLE-$ARCH"
    xcrun strip -rSTx "build/$EXECUTABLE"
fi

echo "▸ Compiling Finder New File extension…"
swiftc -O -parse-as-library -application-extension -emit-executable \
    -target "$TARGET" -sdk "$SDK" "${SDK_COMPAT_FLAGS[@]}" "${BUILD_VARIANT_FLAGS[@]}" \
    Sources/FinderNewFileExtension/FinderNewFileExtension.swift \
    Sources/MacUtilsSuite/Core/FinderNewFileSupport.swift \
    Sources/MacUtilsSuite/Core/FinderNewFileStrings.swift \
    -framework AppKit -framework FinderSync -Xlinker -e -Xlinker _NSExtensionMain \
    -o build/MacUtilsSuiteFinderNewFile

echo "▸ Compiling protected fan helper…"
swiftc -O -target "$TARGET" -sdk "$SDK" "${SDK_COMPAT_FLAGS[@]}" "${BUILD_VARIANT_FLAGS[@]}" \
    Sources/MacUtilsSuite/Services/FanControl/FanControlSupport.swift \
    Sources/MacUtilsSuite/Services/FanControl/FanControlXPC.swift \
    Sources/MacUtilsSuite/Core/CodeSigner.swift \
    Sources/MacUtilsSuite/Services/SystemMonitor/SMCClient.swift \
    Sources/MacUtilsSuite/Services/Metrics/TemperatureSensorSelector.swift \
    Sources/MacUtilsSuite/Services/FanControl/FanControlHardware.swift \
    Sources/FanControlHelper/main.swift \
    -o "build/$FAN_HELPER_ID"
if [[ "$ARCH" == "$HOST_ARCH" ]] || arch -x86_64 /usr/bin/true 2>/dev/null; then
    "build/$FAN_HELPER_ID" --selftest
else
    echo "  helper selftest skipped: this Mac cannot run Intel code (no Rosetta)"
fi

echo "▸ Compiling Now Playing adapter…"
swiftc -O -target "$TARGET" -sdk "$SDK" "${SDK_COMPAT_FLAGS[@]}" -emit-library \
    -module-name MacUtilsSuiteNowPlaying \
    Sources/NowPlayingAdapter/NowPlayingAdapter.swift \
    Sources/NowPlayingAdapter/NowPlayingQueue.swift \
    Sources/NowPlayingAdapter/NowPlayingSelection.swift \
    Sources/MacUtilsSuite/Services/Notch/NotchPlaybackSource.swift \
    Sources/MacUtilsSuite/Services/Notch/NotchPlaybackCommand.swift \
    -o "build/$NOW_PLAYING_ADAPTER"

echo "▸ Generating app icon…"
# Use the same pinned SDK as the app build: the default MacOSX.sdk may be 27,
# whose Command Line Tools copy is missing Foundation headers MakeIcon needs.
swift -sdk "$SDK" Tools/MakeIcon.swift build/AppIcon.iconset
xattr -c -r build/AppIcon.iconset build/AppIcon.icns build/MenuBarIcon.png build/MenuBarIcon@2x.png build/BrandMark.png 2>/dev/null || true
ACTOOL_BIN="$(xcrun --find actool 2>/dev/null || true)"
ICON_TMP="$(mktemp -d)"
ADAPTIVE_SKIP=""
if [[ -z "$ACTOOL_BIN" ]]; then
    ADAPTIVE_SKIP="actool not found (adaptive icons need Xcode 26+)"
else
    echo "▸ Compiling adaptive icon catalog…"
    # actool crashes on File Provider-synced paths, so compile a local copy.
    ditto "Resources/Brand/AppIcon.icon" "$ICON_TMP/AppIcon.icon"
    # Xcode 27 beta actool requires the --compile target directory to already exist.
    mkdir -p "$ICON_TMP/catalog"
    if "$ACTOOL_BIN" "$ICON_TMP/AppIcon.icon" \
            --compile "$ICON_TMP/catalog" \
            --app-icon AppIcon \
            --platform macosx \
            --target-device mac \
            --minimum-deployment-target 14.0 \
            --enable-on-demand-resources NO \
            --output-partial-info-plist "$ICON_TMP/partial-info.plist" \
            >"$ICON_TMP/actool.log" 2>&1 && [[ -s "$ICON_TMP/catalog/Assets.car" ]]; then
        mv "$ICON_TMP/catalog/Assets.car" build/Assets.car
    else
        ADAPTIVE_SKIP="actool could not compile the catalog"
    fi
fi
if [[ -n "$ADAPTIVE_SKIP" ]]; then
    cp "$ICON_TMP/actool.log" build/actool-failure.log 2>/dev/null || true
    echo "  adaptive icon skipped: $ADAPTIVE_SKIP (Dock falls back to AppIcon.icns)"
fi
echo "▸ Assembling and signing bundle…"
STAGE_TMP="$(mktemp -d)"
STAGE="$STAGE_TMP/$APP_NAME.app"
mkdir -p "$STAGE/Contents/MacOS" "$STAGE/Contents/Resources" \
    "$STAGE/Contents/Library/LaunchDaemons" "$STAGE/Contents/Library/LaunchServices"
cp "build/$EXECUTABLE" "$STAGE/Contents/MacOS/$EXECUTABLE"
cp "build/$FAN_HELPER_ID" "$STAGE/Contents/Library/LaunchServices/$FAN_HELPER_ID"
mkdir -p "$STAGE/Contents/Frameworks"
cp "build/$NOW_PLAYING_ADAPTER" "$STAGE/Contents/Frameworks/$NOW_PLAYING_ADAPTER"
cp Resources/now-playing.pl "$STAGE/Contents/Resources/now-playing.pl"
cp Resources/agent-prices.json "$STAGE/Contents/Resources/agent-prices.json"
cp -R Resources/Glossary "$STAGE/Contents/Resources/Glossary"
cp Resources/dev.anglerson.macutilssuite.fan-control.plist \
    "$STAGE/Contents/Library/LaunchDaemons/$FAN_HELPER_ID.plist"
cp Resources/Info.plist "$STAGE/Contents/Info.plist"
FINDER_EXTENSION="$STAGE/Contents/PlugIns/MacUtilsSuiteFinderNewFile.appex"
mkdir -p "$FINDER_EXTENSION/Contents/MacOS" "$FINDER_EXTENSION/Contents/Resources"
cp build/MacUtilsSuiteFinderNewFile "$FINDER_EXTENSION/Contents/MacOS/"
cp Resources/FinderNewFileExtension/Info.plist "$FINDER_EXTENSION/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $APP_BUNDLE_ID.finder-new-file" "$FINDER_EXTENSION/Contents/Info.plist"
for lproj in Resources/FinderNewFileExtension/*.lproj(N); do
    cp -R "$lproj" "$FINDER_EXTENSION/Contents/Resources/"
done
cp -R Resources/FinderNewFileTemplates "$STAGE/Contents/Resources/"
cp CHANGELOG.md "$STAGE/Contents/Resources/CHANGELOG.md"
for lproj in Resources/*.lproj(N); do
    cp -R "$lproj" "$STAGE/Contents/Resources/"
done
if (( DEV )); then
    # A distinct identity so the Developer build installs and runs next to the
    # official app, with its own permissions, preferences and login item.
    /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $APP_BUNDLE_ID" "$STAGE/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleURLTypes:0:CFBundleURLName $APP_BUNDLE_ID.finder-new-file" "$STAGE/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleURLTypes:0:CFBundleURLSchemes:0 macutilssuite-dev-new-file" "$STAGE/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleName $APP_NAME" "$STAGE/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName $APP_NAME" "$STAGE/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Set :CFBundleExecutable $EXECUTABLE" "$STAGE/Contents/Info.plist"
    FAN_PLIST="$STAGE/Contents/Library/LaunchDaemons/$FAN_HELPER_ID.plist"
    /usr/libexec/PlistBuddy -c "Set :Label $FAN_HELPER_ID" "$FAN_PLIST"
    # Login Items shows the helper under the app's own name and icon.
    /usr/libexec/PlistBuddy -c "Set :AssociatedBundleIdentifiers:0 $APP_BUNDLE_ID" "$FAN_PLIST"
    /usr/libexec/PlistBuddy -c "Set :BundleProgram Contents/Library/LaunchServices/$FAN_HELPER_ID" "$FAN_PLIST"
    /usr/libexec/PlistBuddy -c "Delete :MachServices:dev.anglerson.macutilssuite.fan-control" "$FAN_PLIST"
    /usr/libexec/PlistBuddy -c "Add :MachServices:$FAN_HELPER_ID bool true" "$FAN_PLIST"
    # Stamp the source commit + build time so the running dev app shows (in About)
    # exactly which code it was compiled from. Lets you verify it matches HEAD before
    # testing, instead of unknowingly running a stale build. Dev-only; never shipped.
    SHA="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
    [[ -n "$(git status --porcelain 2>/dev/null)" ]] && SHA="$SHA-dirty"
    /usr/libexec/PlistBuddy -c "Add :MacUtilsSuiteBuildCommit string '$SHA · $(date '+%Y-%m-%d %H:%M')'" "$STAGE/Contents/Info.plist"
    echo "  stamped dev build: $SHA"
fi
FAN_HELPER_VERSION="$(
    export LC_ALL=C
    /usr/bin/shasum -a 256 \
        "$STAGE/Contents/Library/LaunchServices/$FAN_HELPER_ID" \
        "$STAGE/Contents/Library/LaunchDaemons/$FAN_HELPER_ID.plist" \
        | /usr/bin/awk '{print $1}' | /usr/bin/shasum -a 256 \
        | /usr/bin/awk '{print $1}'
)"
/usr/libexec/PlistBuddy -c "Add :MacUtilsSuiteFanControlHelperVersion string '$FAN_HELPER_VERSION'" \
    "$STAGE/Contents/Info.plist"
printf 'APPL????' > "$STAGE/Contents/PkgInfo"
cp build/AppIcon.icns "$STAGE/Contents/Resources/AppIcon.icns"
cp Sources/RecorderGIFCodec/vendor/cgif/LICENSE "$STAGE/Contents/Resources/cgif-LICENSE.txt"
cp build/MenuBarIcon.png build/MenuBarIcon@2x.png build/BrandMark.png "$STAGE/Contents/Resources/"
if [[ -f build/Assets.car ]]; then
    cp build/Assets.car "$STAGE/Contents/Resources/Assets.car"
fi
if [[ -d Resources/Gifs ]]; then
    mkdir -p "$STAGE/Contents/Resources/Gifs"
    cp Resources/Gifs/*.gif "$STAGE/Contents/Resources/Gifs/"
fi
if ! cmp -s Resources/Gifs/highlights-notch.gif "$STAGE/Contents/Resources/Gifs/highlights-notch.gif"; then
    echo "Dynamic Island tour GIF is missing or differs from the bundled copy" >&2
    exit 1
fi
if [[ -d Resources/Images ]]; then
    mkdir -p "$STAGE/Contents/Resources/Images"
    cp Resources/Images/* "$STAGE/Contents/Resources/Images/"
fi
xattr -c -r "$STAGE" 2>/dev/null || true

# Signing, in order of preference:
#   1. Developer ID Application — the real, Apple-issued identity used for
#      notarized releases. Signed with the hardened runtime (required for
#      notarization), the app's entitlements and a secure timestamp. Gives a
#      stable, team-based designated requirement, so permissions persist across
#      updates AND Gatekeeper shows no "unverified developer" warning.
#   2. "Anglerson Local Signing" — the legacy stable self-signed identity, kept
#      as a fallback so contributors without a Developer ID still get a constant
#      designated requirement across their local builds.
#   3. Ad-hoc — fresh clone with no identity at all.
DEVID="$(developer_id_identity)"
# Both builds use the same read-only domain for menu presentation; only
# the bundle identifier differs. File requests are authenticated separately.
cp "$ENTITLEMENTS" "$STAGE/Contents/Resources/Signing.entitlements"
FINDER_MENU_ENTITLEMENTS="$FINDER_EXTENSION/Contents/Resources/Signing.entitlements"
cp Resources/FinderNewFileExtension/Entitlements.plist "$FINDER_MENU_ENTITLEMENTS"
/usr/libexec/PlistBuddy -c 'Add :com.apple.security.temporary-exception.shared-preference.read-only array' "$FINDER_MENU_ENTITLEMENTS"
/usr/libexec/PlistBuddy -c "Add :com.apple.security.temporary-exception.shared-preference.read-only:0 string $APP_BUNDLE_ID.finder-new-file-menu" "$FINDER_MENU_ENTITLEMENTS"
codesign_app() {
    local target="$1"
    if [[ -n "$DEVID" ]]; then
        sign_finder_new_file_extension "$target" "$DEVID" 1
        codesign_with_timestamp_retry --force --strip-disallowed-xattrs --options runtime --timestamp \
            --entitlements "$target/Contents/Resources/Signing.entitlements" --sign "$DEVID" "$target"
    elif legacy_identity_installed; then
        sign_finder_new_file_extension "$target" "$LEGACY_IDENTITY"
        codesign --force --strip-disallowed-xattrs "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$target"
    else
        sign_finder_new_file_extension "$target" -
        codesign --force --strip-disallowed-xattrs --sign - "$target"
    fi
}

codesign_fan_helper() {
    local target="$1"
    if [[ -n "$DEVID" ]]; then
        codesign_with_timestamp_retry --force --strip-disallowed-xattrs --options runtime --timestamp \
            --identifier "$FAN_HELPER_ID" --sign "$DEVID" "$target"
    elif legacy_identity_installed; then
        codesign --force --strip-disallowed-xattrs --identifier "$FAN_HELPER_ID" \
            "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$target"
    else
        codesign --force --strip-disallowed-xattrs --identifier "$FAN_HELPER_ID" --sign - "$target"
    fi
}

codesign_now_playing_adapter() {
    local target="$1"
    if [[ -n "$DEVID" ]]; then
        codesign_with_timestamp_retry --force --strip-disallowed-xattrs --options runtime --timestamp \
            --identifier "$NOW_PLAYING_ADAPTER_ID" --sign "$DEVID" "$target"
    elif legacy_identity_installed; then
        codesign --force --strip-disallowed-xattrs --identifier "$NOW_PLAYING_ADAPTER_ID" \
            "${LOCAL_SIGN_ARGS[@]}" --sign "$LEGACY_IDENTITY" "$target"
    else
        codesign --force --strip-disallowed-xattrs --identifier "$NOW_PLAYING_ADAPTER_ID" --sign - "$target"
    fi
}

sign_bundle() {
    local bundle="$1"
    local executable="$bundle/Contents/MacOS/$EXECUTABLE"
    local helper="$bundle/Contents/Library/LaunchServices/$FAN_HELPER_ID"
    local adapter="$bundle/Contents/Frameworks/$NOW_PLAYING_ADAPTER"

    if [[ -n "$DEVID" ]]; then
        echo "  signing with Developer ID (hardened runtime): $DEVID"
    elif legacy_identity_installed; then
        echo "  signing with legacy self-signed identity: $LEGACY_IDENTITY"
    else
        echo "  signing ad-hoc (no identity installed — run Tools/setup-signing.sh)"
    fi
    [[ -f "$helper" ]] && codesign_fan_helper "$helper"
    [[ -f "$adapter" ]] && codesign_now_playing_adapter "$adapter"
    codesign_app "$bundle"

    # If local filesystem metadata invalidates the first signature, sign once
    # more. The installed Developer bundle is signed again after the final copy.
    if ! codesign --verify --deep --strict "$bundle" >/dev/null 2>&1; then
        echo "  re-signing after filesystem metadata settled"
        xattr -c -r "$bundle" 2>/dev/null || true
        [[ -f "$helper" ]] && codesign_fan_helper "$helper"
        [[ -f "$adapter" ]] && codesign_now_playing_adapter "$adapter"
        codesign_app "$bundle"
    fi
    [[ -f "$executable" ]] && codesign --verify --strict "$executable"
    [[ -f "$helper" ]] && codesign --verify --strict "$helper"
    [[ -f "$adapter" ]] && codesign --verify --strict "$adapter"
    codesign --verify --deep --strict "$bundle"
}

sign_installed_bundle() {
    local bundle="$1"
    wait_for_install_metadata "$bundle"
    sign_bundle "$bundle"
}

sign_bundle "$STAGE"

process_is_running() {
    local proc="$1"
    if (( ${#proc} > 15 )); then
        pgrep -f "/Contents/MacOS/$proc" >/dev/null 2>&1
    else
        pgrep -x "$proc" >/dev/null 2>&1
    fi
}

stop_process() {
    local proc="$1"
    if (( ${#proc} > 15 )); then
        pkill -f "/Contents/MacOS/$proc" 2>/dev/null || true
    else
        pkill -x "$proc" 2>/dev/null || true
    fi
    for _ in {1..50}; do
        if ! process_is_running "$proc"; then
            return 0
        fi
        sleep 0.1
    done
    echo "✗ $proc is still running — quit it and retry" >&2
    return 1
}

wait_for_install_metadata() {
    local bundle="$1"
    local missing
    for _ in {1..50}; do
        missing=0
        while IFS= read -r file; do
            if ! xattr -p com.apple.provenance "$file" >/dev/null 2>&1; then
                missing=1
                break
            fi
        done < <(find "$bundle/Contents" -type f ! -path "*/_CodeSignature/*")
        if (( missing == 0 )); then
            return 0
        fi
        sleep 0.1
    done
}

# Installed development builds only need the copy in /Applications. Retaining
# another app in each checkout pollutes application search with stale builds.
if (( DEV )); then
    for old_bundle in "build/stage/$APP_NAME.app" "build/stage.noindex/$APP_NAME.app"; do
        if [[ -d "$old_bundle" ]]; then
            /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
                -u "$PWD/$old_bundle" >/dev/null 2>&1 || true
            rm -rf "$old_bundle"
        fi
    done
fi

if (( !DEV || !INSTALL )); then
    STAGE_DIRECTORY="build/stage"
    (( DEV )) && STAGE_DIRECTORY="build/stage.noindex"
    mkdir -p "$STAGE_DIRECTORY"
    BUILD_STAGE="$STAGE_DIRECTORY/$APP_NAME.app"
    rm -rf "$BUILD_STAGE"
    ditto --noextattr --noqtn "$STAGE" "$BUILD_STAGE"
    xattr -c -r "$BUILD_STAGE" 2>/dev/null || true
    if ! codesign --verify --deep --strict "$BUILD_STAGE" >/dev/null 2>&1; then
        if xattr -lr "$BUILD_STAGE" 2>/dev/null | grep -Eq 'com\.apple\.(FinderInfo|ResourceFork|provenance|fileprovider)'; then
            echo "  staging copy has local filesystem metadata; temp bundle was verified"
        else
            codesign --verify --deep --strict "$BUILD_STAGE"
        fi
    fi
    echo "✓ Bundle ready: $BUILD_STAGE"
fi

if (( INSTALL )); then
    echo "▸ Installing into /Applications…"
    stop_process "$EXECUTABLE"
    # Only an official install replaces the pre-rename official apps. The
    # Developer variant must coexist with them just as it does with MacUtils Suite.
    if (( ! DEV )); then
        for legacy in "Veyra:Veyra"; do
            name="${legacy%%:*}"; proc="${legacy##*:}"
            if [[ -d "/Applications/$name.app" ]]; then
                stop_process "$proc"
                rm -rf "/Applications/$name.app"
                echo "  (legacy $name.app removed)"
            fi
        done
    fi
    INSTALL_DEST="/Applications/$APP_NAME.app"
    rm -rf "$INSTALL_DEST"
    ditto --noextattr --noqtn "$STAGE" "$INSTALL_DEST"
    sign_installed_bundle "$INSTALL_DEST"
    echo "✓ Installed: $INSTALL_DEST"
fi
