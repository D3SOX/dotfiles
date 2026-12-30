#!/usr/bin/env bash
set -euo pipefail

# The caller holds the device lock and, for nonbaseline AVDs, the port lock.
# The emulator discards everything written to the AVD when it stops, so no task
# inherits another's PIN, settings or apps. A guest reboot keeps the state.
# --writable saves the changes instead.
mode=(-read-only)
if [[ ${1-} == --writable ]]; then
  mode=()
  shift
fi
if [[ $# -lt 2 || $# -gt 3 || ! $1 =~ ^[a-zA-Z0-9_-]+$ || ! $2 =~ ^[0-9]+$ || ! ${3-host} =~ ^(host|swangle)$ ]]; then
  echo 'Usage: start-emulator.sh [--writable] AVD_NAME CONSOLE_PORT [host|swangle]' >&2
  exit 2
fi

# The emulator prefers ANDROID_HOME, which the login shell points at the
# image-less /opt/android-sdk, so set both.
export ANDROID_SDK_ROOT=/run/media/nico/200GB_DATA/android-emulator-sdk
export ANDROID_HOME=$ANDROID_SDK_ROOT
export ANDROID_AVD_HOME=/run/media/nico/200GB_DATA/android-emulator-avds
serial=emulator-$2

# The emulator keeps the -read-only overlays, several GB, in ANDROID_TMP. It
# ignores TMPDIR and defaults to /tmp, a tmpfs with a quota per user. It leaves
# them behind when it crashes or is killed, so give each launch its own directory.
# If this script is killed too, agent-run deletes the directory with TMPDIR.
ANDROID_TMP=$(mktemp -d "${TMPDIR:-/var/tmp}/android-emulator.XXXXXXXX")
export ANDROID_TMP
trap 'rm -rf "$ANDROID_TMP"' EXIT

# Graphics: host renders on the GPU, with a small fraction of the CPU time that
# software rendering takes. Even without a window it needs an X display with
# hardware acceleration, so fall back to software rendering without one. Emulator
# 37.x segfaults in RenderThread with swiftshader and swiftshader_indirect, so use
# swangle (ANGLE over SwiftShader Vulkan) for that. The launcher picks its GL
# library from -gpu before reading config.ini, so pass it explicitly; the startup
# log's Graphics Adapter names the GPU, or ANGLE with swangle.
gpu=${3-}
if [[ -z $gpu ]]; then
  gpu=swangle
  [[ $(glxinfo -B 2>/dev/null) != *'Accelerated: yes'* ]] || gpu=host
fi
echo "start-emulator.sh: rendering with -gpu $gpu"

# Boot crashes: emulator 37.x's modem simulator (API 30+ images) has a data race
# (ChannelMonitor) that segfaults up to a quarter of cold boots about 13 seconds
# in; hw.gsmModem=no does not avoid it. Relaunch only crashes that happen before
# boot completes. A 139 after boot, including the frequent harmless one during
# `adb emu kill`, goes to the caller.
trap 'kill $(jobs -p) 2>/dev/null; wait; exit 143' INT TERM HUP
for attempt in 1 2 3 4 5; do
  "$ANDROID_SDK_ROOT/emulator/emulator" \
    -avd "$1" -port "$2" -no-window -no-audio -no-boot-anim \
    -gpu "$gpu" -no-snapshot "${mode[@]}" &
  emulator=$!
  booted=
  until [[ $(timeout 10 adb -s "$serial" shell getprop sys.boot_completed 2>/dev/null) == 1* ]]; do
    kill -0 "$emulator" 2>/dev/null || break
    sleep 2
  done
  if kill -0 "$emulator" 2>/dev/null; then
    booted=1
    echo "EMULATOR_BOOTED serial=$serial"
  fi
  status=0
  wait "$emulator" || status=$?
  if [[ -n $booted ]] || ((status != 139 || attempt == 5)); then
    exit "$status"
  fi
  echo "start-emulator.sh: emulator segfaulted during boot; relaunching ($attempt/4)" >&2
done
