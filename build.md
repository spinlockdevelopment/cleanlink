# Building, signing, and installing Clean Link

The normal installation is intentionally one command:

```sh
./build.sh
```

This document explains what that command does and provides manual alternatives.

## Requirements

- macOS with the Shortcuts app and `/usr/bin/shortcuts`
- An Apple Account signed into iCloud on the Mac
- Git
- Apple command-line developer tools only if installing the optional clipboard
  monitor

Apple requires iCloud authentication when `shortcuts sign` creates a signed
shortcut file.

## Clone and build

```sh
git clone https://github.com/spinlockdevelopment/cleanlink.git
cd cleanlink
./build.sh
```

The script:

1. Checks that `plutil`, `shortcuts`, and the editable source are available.
2. Validates `Clean Link.source.plist`.
3. Confirms the shortcut is an `ActionExtension` with Shortcut Input enabled.
4. Creates `dist/Clean Link.unsigned.shortcut` as an Apple binary plist.
5. Signs `dist/Clean Link.shortcut` using Apple's `anyone` signing mode.
6. Opens the signed file in Shortcuts so you can approve **Add Shortcut**.

Generated files in `dist/` are ignored by Git.

### Build without opening Shortcuts

```sh
./build.sh --no-open
```

### Restrict who can import the shortcut

The default `anyone` mode is appropriate for AirDrop and installation on your
own devices. To restrict the output to people who have you in Contacts:

```sh
./build.sh --mode people-who-know-me
```

## Install on macOS

The default build opens `dist/Clean Link.shortcut` automatically. Review the
workflow and click **Add Shortcut**.

If the file was built with `--no-open`, import it later with:

```sh
open "dist/Clean Link.shortcut"
```

Confirm the exact installed name:

```sh
shortcuts list | grep -F "Clean Link"
```

The clipboard monitor invokes the shortcut by this name.

## AirDrop to iPhone or iPad

1. Open the repository's `dist` folder in Finder.
2. Right-click `Clean Link.shortcut`.
3. Choose **Share → AirDrop**.
4. Select the iPhone or iPad.
5. On the device, open the received file, review it, and tap **Add Shortcut**.

Alternatively, put the signed file in iCloud Drive and open it from Files. If
Shortcuts iCloud Sync is enabled, importing on the Mac may also sync Clean Link
to the mobile device automatically.

## Configure the iOS Share Sheet

The source contains the required Share Sheet metadata:

```text
WFWorkflowTypes = ActionExtension
WFWorkflowHasShortcutInputVariables = true
```

After importing, verify the device-side setting:

1. Open **Shortcuts** and edit **Clean Link**.
2. Open **Details**.
3. Turn on **Show in Share Sheet**.
4. Set accepted input to **URLs** and **Text**.
5. Tap **Done**.

To make it easier to reach from a particular app:

1. Share a webpage or link from that app.
2. If Clean Link appears in the horizontal options, use **More → Edit**, enable
   it, add it to Favorites, and reorder it.
3. If it appears in the lower actions list, use **Edit Actions**, add it to
   Favorites, and reorder it.

iOS stores Share Sheet visibility and ordering separately for each source app;
the shortcut cannot force this preference during import.

If Clean Link is missing, confirm **Show in Share Sheet** is enabled and that
the shared content is a URL or text. iOS hides shortcuts whose accepted input
does not match the current item.

## Install the macOS clipboard monitor

Import the shortcut first, then run:

```sh
./macos-clipboard-monitor/install.sh
```

If Apple command-line developer tools are missing:

```sh
xcode-select --install
```

The installer compiles the native monitor and registers a per-user LaunchAgent.
No `sudo` is required. It recognizes complete HTTP and HTTPS URLs, invokes Clean
Link, and ignores the clipboard update created by the shortcut to prevent loops.

Inspect its log:

```sh
tail -f "$HOME/Library/Application Support/CleanLink/monitor.log"
```

Remove it:

```sh
./macos-clipboard-monitor/uninstall.sh
```

## Manual build and signing

The canonical editable source is `Clean Link.source.plist`. To reproduce the
script manually:

```sh
mkdir -p dist
cp "Clean Link.source.plist" "dist/Clean Link.unsigned.shortcut"
plutil -lint "dist/Clean Link.unsigned.shortcut"
plutil -convert binary1 "dist/Clean Link.unsigned.shortcut"

shortcuts sign \
  --mode anyone \
  --input "dist/Clean Link.unsigned.shortcut" \
  --output "dist/Clean Link.shortcut"
```

Do not edit the signed output. Edit `Clean Link.source.plist`, rebuild, and sign
a new file.

## Troubleshooting

### “You must be signed into iCloud”

Open **System Settings → Apple Account**, sign into iCloud, confirm Shortcuts is
enabled for iCloud, and rerun `./build.sh`.

### The shortcut does not appear in the Share Sheet

Open its Details screen and enable **Show in Share Sheet**. Confirm the accepted
types include URLs and Text. Try sharing a webpage from Safari; an image-only or
file-only share will not match this shortcut.

### The clipboard monitor reports that Clean Link cannot be found

Import `dist/Clean Link.shortcut` on the Mac and keep its installed name exactly
`Clean Link`, then rerun the monitor installer.

## Apple documentation

- [Launch a shortcut from another app on iPhone or iPad](https://support.apple.com/guide/shortcuts/apd163eb9f95/ios)
- [Customize sharing options on iPhone](https://support.apple.com/guide/iphone/iphc572ca489/ios)
- [Understanding input types in Shortcuts](https://support.apple.com/guide/shortcuts/apd7644168e1/ios)
