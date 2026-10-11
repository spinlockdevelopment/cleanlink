#!/bin/sh
# Run on a Mac signed into iCloud. Pulls the unsigned Clean Link build and the
# clipboard monitor binary from a remote machine over SSH, signs both, keeps
# copies beside this script, pushes them back, and installs both on this Mac.
set -eu

usage() {
    cat <<'USAGE'
Usage: ./sign-remote-cleanlink.sh [--mode anyone|people-who-know-me] [--identity NAME] user@host remote-repo-dir

remote-repo-dir is the Clean Link checkout on the remote. Defaults: mode=anyone,
identity=first valid code-signing identity on this Mac, else ad-hoc (-).
Run ./build.sh on the remote first so dist/ holds the unsigned shortcut and
clean-link-monitor.
USAGE
}

signing_mode="anyone"
identity=""
while [ "$#" -gt 0 ]; do
    case "$1" in
        --mode|--identity)
            [ "$#" -ge 2 ] || { usage >&2; exit 2; }
            [ "$1" = "--mode" ] && signing_mode=$2 || identity=$2
            shift 2
            ;;
        -h|--help) usage; exit 0 ;;
        *) break ;;
    esac
done
[ "$#" -eq 2 ] || { usage >&2; exit 2; }

remote=$1
remote_repo=$2
remote_dist="$remote_repo/dist"
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

case "$signing_mode" in
    anyone|people-who-know-me) ;;
    *) echo "error: signing mode must be anyone or people-who-know-me" >&2; exit 2 ;;
esac

# The path is single-quoted in the remote shell commands below.
case "$remote_repo" in
    *"'"*) echo "error: remote path must not contain single quotes" >&2; exit 2 ;;
esac

for required_command in codesign plutil security shortcuts ssh tar; do
    command -v "$required_command" >/dev/null 2>&1 || {
        echo "error: required command not found: $required_command" >&2
        exit 1
    }
done

if [ -z "$identity" ]; then
    identity=$(security find-identity -v -p codesigning | awk -F'"' 'NF > 2 { print $2; exit }')
    [ -n "$identity" ] || identity="-"
fi

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
unsigned="$work_dir/dist/Clean Link.unsigned.shortcut"
monitor="$work_dir/dist/clean-link-monitor"
signed="$work_dir/Clean Link.shortcut"

echo "Pulling unsigned shortcut, monitor, and installer from $remote..."
ssh "$remote" "tar -C '$remote_repo' -cf - 'dist/Clean Link.unsigned.shortcut' dist/clean-link-monitor macos-clipboard-monitor/install.sh macos-clipboard-monitor/com.cleanlink.clipboard-monitor.plist" \
    | tar -C "$work_dir" -xf -
plutil -lint "$unsigned"

echo "Signing shortcut for $signing_mode..."
shortcuts sign --mode "$signing_mode" --input "$unsigned" --output "$signed"
[ -s "$signed" ] || { echo "error: signing produced no output" >&2; exit 1; }

[ "$identity" = "-" ] && echo "Signing monitor ad-hoc (no code-signing identity found)..." \
    || echo "Signing monitor as: $identity"
codesign --force --options runtime --sign "$identity" "$monitor"
codesign --verify --verbose "$monitor"

echo "Saving signed copies to $script_dir..."
cp "$signed" "$script_dir/Clean Link.shortcut"
cp "$monitor" "$script_dir/clean-link-monitor"

# Write to a temp name, then rename, so a dropped connection leaves no partial file.
push() {
    ssh "$remote" "cat > '$remote_dist/$2.part' && chmod $3 '$remote_dist/$2.part' && mv '$remote_dist/$2.part' '$remote_dist/$2'" < "$1"
}
echo "Pushing signed files to $remote..."
push "$signed" "Clean Link.shortcut" 644
push "$monitor" "clean-link-monitor" 755

echo "Installing clipboard monitor on this Mac..."
sh "$work_dir/macos-clipboard-monitor/install.sh" --binary "$script_dir/clean-link-monitor"

# The monitor runs the shortcut named exactly "Clean Link" on this Mac.
echo "Opening the signed shortcut for import; approve it in Shortcuts."
open "$script_dir/Clean Link.shortcut"

echo "Done:"
echo "  $script_dir/Clean Link.shortcut"
echo "  $script_dir/clean-link-monitor"
echo "  $remote:$remote_dist/ (both)"
