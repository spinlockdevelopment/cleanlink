#!/bin/sh
# Run on a Mac signed into iCloud. Pulls the unsigned Clean Link build from a
# remote machine over SSH, signs it locally, and pushes the signed file back.
set -eu

usage() {
    cat <<'USAGE'
Usage: ./sign-remote.sh [--mode anyone|people-who-know-me] user@host [remote-repo-dir]

Defaults: remote-repo-dir=/path/to/clean-link, mode=anyone.
Run ./build.sh on the remote first so dist/Clean Link.unsigned.shortcut exists.
USAGE
}

signing_mode="anyone"
if [ "${1:-}" = "--mode" ]; then
    [ "$#" -ge 2 ] || { usage >&2; exit 2; }
    signing_mode=$2
    shift 2
fi
case "${1:-}" in -h|--help) usage; exit 0 ;; esac
[ "$#" -ge 1 ] || { usage >&2; exit 2; }

remote=$1
remote_dist="${2:-/path/to/clean-link}/dist"

case "$signing_mode" in
    anyone|people-who-know-me) ;;
    *) echo "error: signing mode must be anyone or people-who-know-me" >&2; exit 2 ;;
esac

# The path is single-quoted in the remote shell command below.
case "$remote_dist" in
    *"'"*) echo "error: remote path must not contain single quotes" >&2; exit 2 ;;
esac

for required_command in plutil shortcuts ssh; do
    command -v "$required_command" >/dev/null 2>&1 || {
        echo "error: required command not found: $required_command" >&2
        exit 1
    }
done

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
unsigned="$work_dir/Clean Link.unsigned.shortcut"
signed="$work_dir/Clean Link.shortcut"

echo "Pulling unsigned shortcut from $remote..."
ssh "$remote" "cat '$remote_dist/Clean Link.unsigned.shortcut'" > "$unsigned"
plutil -lint "$unsigned"

echo "Signing for $signing_mode..."
shortcuts sign --mode "$signing_mode" --input "$unsigned" --output "$signed"
[ -s "$signed" ] || { echo "error: signing produced no output" >&2; exit 1; }

echo "Pushing signed shortcut to $remote..."
# Write to a temp name, then rename, so a dropped connection leaves no partial file.
ssh "$remote" "cat > '$remote_dist/Clean Link.shortcut.part' && mv '$remote_dist/Clean Link.shortcut.part' '$remote_dist/Clean Link.shortcut'" < "$signed"

echo "Done: $remote:$remote_dist/Clean Link.shortcut"
