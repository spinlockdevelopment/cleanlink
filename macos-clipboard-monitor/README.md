# Clean Link clipboard monitor for macOS

This tiny native background process watches the macOS clipboard. When the
clipboard changes to a complete `http://` or `https://` URL, it invokes the
Apple Shortcut named **Clean Link** and passes the URL as Shortcut Input.
The shortcut replaces the clipboard with its cleaned result.

Ordinary text, file copies, images, email addresses, and non-web URL schemes are
ignored. The clipboard update made by Clean Link is also ignored to prevent a
loop.

## Requirements

- macOS with `/usr/bin/shortcuts` and the Apple command-line developer tools
- The signed **Clean Link** shortcut imported under that exact name

## Install

From Terminal in this directory:

```sh
chmod +x install.sh uninstall.sh
./install.sh
```

The installer compiles the small native Objective-C source and registers a per-user LaunchAgent.
It starts automatically at login.

## Check it

Copy a URL containing a tracker, wait about half a second, and paste it:

```text
https://example.com/page?utm_source=test&id=42
```

The clipboard should become:

```text
https://example.com/page?id=42
```

View diagnostic output with:

```sh
tail -f "$HOME/Library/Application Support/CleanLink/monitor.log"
```

## Remove

```sh
./uninstall.sh
```
