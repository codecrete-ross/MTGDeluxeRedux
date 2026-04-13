#!/usr/bin/env bash
# Verify that duplicate TTS scripts stay consistent within their group.
# These scripts are attached to different TTS objects (different GUIDs) but
# must contain identical code. When fixing a bug in one, copy to all others.
#
# Usage: bash tools/check_duplicates.sh
set -euo pipefail

FAIL=0
SRC="src/objects"

check_group() {
    local label="$1"
    shift
    local canonical="$1"
    shift

    for file in "$@"; do
        if ! diff -q "$canonical" "$file" > /dev/null 2>&1; then
            echo "MISMATCH in $label:"
            echo "  canonical: $canonical"
            echo "  differs:   $file"
            diff --unified=3 "$canonical" "$file" | head -20
            echo ""
            FAIL=1
        fi
    done
}

echo "Checking duplicate file groups..."

# Standard Command Zone (4 files, should be identical)
# Note: Greens is missing a trailing newline in the original — using Blues as canonical
check_group "Standard Command Zone" \
    "$SRC/Blues_Command_Zone.8a7324.lua" \
    "$SRC/Reds_Command_Zone.d3458b.lua" \
    "$SRC/Whites_Command_Zone.5a046b.lua" \
    "$SRC/Greens_Command_Zone.5667d8.lua"

# Partner Command Zone (4 files, should be identical)
check_group "Partner Command Zone" \
    "$SRC/Blues_Command_Zone_Partner.33a8d8.lua" \
    "$SRC/Greens_Command_Zone_Partner.26f103.lua" \
    "$SRC/Reds_Command_Zone_Partner.63026f.lua" \
    "$SRC/Whites_Command_Zone_Partner.187eab.lua"

# Hand Cards Counter (4 files, should be identical)
check_group "Hand Cards Counter" \
    "$SRC/Blues_Hand_Cards_counter.6d88d4.lua" \
    "$SRC/Greens_Hand_Cards_counter.c87c8f.lua" \
    "$SRC/Reds_Hand_Cards_counter.cbd824.lua" \
    "$SRC/Whites_Hand_Cards_counter.ed7f56.lua"

# Turn scripts (4 files, should be identical)
check_group "Turn" \
    "$SRC/Turn.13aa7f.lua" \
    "$SRC/Turn.94a28c.lua" \
    "$SRC/Turn.a657a3.lua" \
    "$SRC/Turn.cef7f1.lua"

if [ "$FAIL" -eq 0 ]; then
    echo "All duplicate groups are consistent."
else
    echo "FAILED: Some duplicate files have drifted. Fix one and copy to others."
    exit 1
fi
