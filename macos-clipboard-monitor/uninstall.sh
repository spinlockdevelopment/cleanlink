#!/bin/sh
set -eu

service_label="com.cleanlink.clipboard-monitor"
support_dir="$HOME/Library/Application Support/CleanLink"
agent_path="$HOME/Library/LaunchAgents/$service_label.plist"
launch_domain="gui/$(id -u)"

if /bin/launchctl print "$launch_domain/$service_label" >/dev/null 2>&1; then
    /bin/launchctl bootout "$launch_domain/$service_label"
fi

rm -f "$agent_path"
rm -f "$support_dir/clean-link-monitor" "$support_dir/monitor.log"
rmdir "$support_dir" 2>/dev/null || true

echo "Clean Link clipboard monitor was removed."
