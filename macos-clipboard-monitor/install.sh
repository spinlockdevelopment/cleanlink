#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
service_label="com.cleanlink.clipboard-monitor"
support_dir="$HOME/Library/Application Support/CleanLink"
binary_path="$support_dir/clean-link-monitor"
log_path="$support_dir/monitor.log"
agent_path="$HOME/Library/LaunchAgents/$service_label.plist"
launch_domain="gui/$(id -u)"

mkdir -p "$support_dir" "$HOME/Library/LaunchAgents"

/usr/bin/clang -O2 -fobjc-arc -fblocks -framework Foundation -framework AppKit \
    "$script_dir/CleanLinkClipboardMonitor.m" \
    -o "$binary_path"

"$binary_path" --self-test

cp "$script_dir/com.cleanlink.clipboard-monitor.plist" "$agent_path"
/usr/bin/plutil -replace ProgramArguments.0 -string "$binary_path" "$agent_path"
/usr/bin/plutil -replace StandardOutPath -string "$log_path" "$agent_path"
/usr/bin/plutil -replace StandardErrorPath -string "$log_path" "$agent_path"
/usr/bin/plutil -lint "$agent_path"

if /bin/launchctl print "$launch_domain/$service_label" >/dev/null 2>&1; then
    /bin/launchctl bootout "$launch_domain/$service_label"
fi

/bin/launchctl bootstrap "$launch_domain" "$agent_path"
/bin/launchctl enable "$launch_domain/$service_label"
/bin/launchctl kickstart -k "$launch_domain/$service_label"

echo "Clean Link clipboard monitor is installed and running."
echo "Log: $log_path"
