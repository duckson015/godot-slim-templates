#!/usr/bin/env bash
# Turns profiles/<PROFILE>/ into SCons arguments (paths relative to the godot folder).
set -e
P="cfg/profiles/$PROFILE"
if [ ! -f "$P/custom.py" ]; then
  echo "::error::profiles/$PROFILE/custom.py not found. Check the profile name."
  exit 1
fi
ARGS="profile=../$P/custom.py"
G=$(ls "$P"/*.gdbuild 2>/dev/null | head -1 || true)
if [ -n "$G" ]; then
  ARGS="$ARGS build_profile=../$G"
  echo "Using class list: $G"
else
  echo "No .gdbuild in profiles/$PROFILE, building without a class list."
fi
echo "args=$ARGS" >> "$GITHUB_OUTPUT"
