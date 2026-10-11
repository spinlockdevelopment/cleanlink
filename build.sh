#!/bin/sh
set -eu

repository_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_path="$repository_dir/Clean Link.source.plist"
output_dir="$repository_dir/dist"
unsigned_path="$output_dir/Clean Link.unsigned.shortcut"
signed_path="$output_dir/Clean Link.shortcut"
monitor_path="$output_dir/clean-link-monitor"
signing_mode="anyone"
open_after_build=true

usage() {
    cat <<'USAGE'
Usage: ./build.sh [--no-open] [--mode anyone|people-who-know-me]

Builds and signs Clean Link into the dist directory. By default, the signed
shortcut opens in Shortcuts so the user can approve the import.
USAGE
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --no-open)
            open_after_build=false
            ;;
        --mode)
            shift
            if [ "$#" -eq 0 ]; then
                echo "error: --mode requires a value" >&2
                usage >&2
                exit 2
            fi
            signing_mode=$1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "error: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

case "$signing_mode" in
    anyone|people-who-know-me) ;;
    *)
        echo "error: signing mode must be anyone or people-who-know-me" >&2
        exit 2
        ;;
esac

if [ "$(uname -s)" != "Darwin" ]; then
    echo "error: Clean Link must be built and signed on macOS" >&2
    exit 1
fi

for required_command in clang plutil shortcuts; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
        echo "error: required command not found: $required_command" >&2
        exit 1
    fi
done

if [ ! -f "$source_path" ]; then
    echo "error: shortcut source not found: $source_path" >&2
    exit 1
fi

mkdir -p "$output_dir"

echo "Validating shortcut source..."
plutil -lint "$source_path"

workflow_type=$(plutil -extract WFWorkflowTypes.0 raw "$source_path")
has_shortcut_input=$(plutil -extract WFWorkflowHasShortcutInputVariables raw "$source_path")

if [ "$workflow_type" != "ActionExtension" ] || [ "$has_shortcut_input" != "true" ]; then
    echo "error: source is not configured for Share Sheet Shortcut Input" >&2
    exit 1
fi

echo "Building unsigned shortcut..."
cp "$source_path" "$unsigned_path"
plutil -convert binary1 "$unsigned_path"
plutil -lint "$unsigned_path"

echo "Building clipboard monitor..."
clang -O2 -fobjc-arc -fblocks -framework Foundation -framework AppKit \
    "$repository_dir/macos-clipboard-monitor/CleanLinkClipboardMonitor.m" \
    -o "$monitor_path"
"$monitor_path" --self-test

echo "Signing shortcut for $signing_mode..."
rm -f "$signed_path"
if ! shortcuts sign \
    --mode "$signing_mode" \
    --input "$unsigned_path" \
    --output "$signed_path"; then
    echo >&2
    echo "Signing failed. Confirm this Mac is signed into iCloud, then rerun ./build.sh." >&2
    exit 1
fi

echo
echo "Build complete:"
echo "  $signed_path"
echo
echo "AirDrop that file to an iPhone or iPad to install Clean Link there."

if [ "$open_after_build" = true ]; then
    echo "Opening the signed shortcut for macOS import..."
    open "$signed_path"
fi
