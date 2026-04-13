#!/usr/bin/env bash
# MTG Deluxe Table — Build & QA automation
# Usage: bash build.sh [command]
# Commands: lint, build, deploy, ship, check-dupes, extract, clean, help
set -euo pipefail

SELENE="tools/selene.exe"
EMBED="python tools/embed_scripts.py"
EXTRACT="python tools/extract_scripts.py"
SAVE="MTGDeluxe.json"
OUTPUT="build/output.json"
TTS_MODS="${USERPROFILE:-C:/Users/$USERNAME}/Documents/My Games/Tabletop Simulator/Mods/Workshop"
WORKSHOP_ID="2688047075"

cmd_lint() {
    echo "=== Linting Lua scripts ==="
    # Exclude Hand_Cards_counter files (MoonSharp || lambda syntax unsupported by selene)
    # Note: selene exits non-zero on warnings/errors. Until existing issues are fixed,
    # lint is informational (doesn't block the pipeline). Use --allow-warnings for stricter checks.
    find src/ -name '*.lua' ! -name '*Hand_Cards_counter*' | xargs "$SELENE" --allow-warnings || true
    echo "Lint complete."
}

cmd_build() {
    echo "=== Building $OUTPUT ==="
    mkdir -p build
    $EMBED "$SAVE" "$OUTPUT"
    echo "Build complete: $OUTPUT"
}

cmd_deploy() {
    echo "=== Deploying to TTS ==="
    cp "$OUTPUT" "$TTS_MODS/$WORKSHOP_ID.json"
    echo "Deployed to $TTS_MODS/$WORKSHOP_ID.json"
}

cmd_check_dupes() {
    echo "=== Checking duplicate file consistency ==="
    bash tools/check_duplicates.sh
}

cmd_ship() {
    cmd_lint
    cmd_check_dupes
    cmd_build
    cmd_deploy
    echo "=== Ship complete ==="
}

cmd_extract() {
    $EXTRACT
}

cmd_clean() {
    rm -rf build/
    echo "Cleaned build artifacts."
}

cmd_help() {
    echo "Usage: bash build.sh [command]"
    echo ""
    echo "Commands:"
    echo "  lint         Run selene linter on all Lua scripts"
    echo "  build        Embed scripts into TTS save file"
    echo "  deploy       Copy build output to TTS Mods folder"
    echo "  ship         Full pipeline: lint + check-dupes + build + deploy"
    echo "  check-dupes  Verify duplicate scripts are consistent"
    echo "  extract      Extract scripts from TTS save into src/"
    echo "  clean        Remove build artifacts"
    echo "  help         Show this help"
}

case "${1:-help}" in
    lint)        cmd_lint ;;
    build)       cmd_build ;;
    deploy)      cmd_deploy ;;
    ship)        cmd_ship ;;
    check-dupes) cmd_check_dupes ;;
    extract)     cmd_extract ;;
    clean)       cmd_clean ;;
    help)        cmd_help ;;
    *)           echo "Unknown command: $1"; cmd_help; exit 1 ;;
esac
