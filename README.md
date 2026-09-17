# Clean Link

Clean Link removes common marketing and advertising parameters from copied or
shared web links while preserving ordinary query parameters and URL fragments.

It has two ways to run:

- **iPhone and iPad:** choose **Clean Link** from the Share Sheet, then paste the
  cleaned URL into Messages or another app.
- **macOS:** an optional native clipboard monitor runs Clean Link automatically
  whenever the clipboard changes to an HTTP or HTTPS URL.

## Repository contents

| Path | Purpose |
| --- | --- |
| `Clean Link.source.plist` | Canonical, editable XML source for the shortcut |
| `Clean Link.unsigned.shortcut` | Generated binary plist ready for Apple signing |
| `Clean Link.shortcut` | Signed build output; generated locally and ignored by Git |
| `Clean Link Viewer.html` | Offline, readable workflow viewer with XML file loading |
| `export-source.sh` | Converts a binary shortcut plist back to readable XML |
| `macos-clipboard-monitor/` | Native clipboard watcher and per-user LaunchAgent installer |
| `Clean_Paste.shortcut` | Original legacy input file, retained for reference |

The `.shortcut` format is a binary Apple property list, not conventional source
code. Make changes in `Clean Link.source.plist`, then rebuild and sign it.

## What the shortcut does

The shortcut is configured as an Apple `ActionExtension` and accepts **URLs** or
**Text** as Shortcut Input. It:

1. Receives the URL or text supplied by the Share Sheet or command line.
2. Removes `utm_*`, `fbclid`, `gclid`, `dclid`, `msclkid`, `igshid`, `mc_cid`,
   `mc_eid`, `mkt_tok`, and `vero_*` query parameters.
3. Removes a trailing empty `?` or `&` separator.
4. Copies the cleaned result to the clipboard.

## Build the unsigned shortcut

Run these commands from the repository root on macOS:

```sh
cp "Clean Link.source.plist" "Clean Link.unsigned.shortcut"
plutil -lint "Clean Link.unsigned.shortcut"
plutil -convert binary1 "Clean Link.unsigned.shortcut"
```

Verify its Share Sheet metadata:

```sh
plutil -extract WFWorkflowTypes.0 raw "Clean Link.unsigned.shortcut"
plutil -extract WFWorkflowHasShortcutInputVariables raw "Clean Link.unsigned.shortcut"
```

The expected values are `ActionExtension` and `true`.

## Sign the shortcut

Apple requires the Mac running `shortcuts sign` to be signed into iCloud.

```sh
shortcuts sign \
  --mode anyone \
  --input "Clean Link.unsigned.shortcut" \
  --output "Clean Link.shortcut"
```

`--mode anyone` creates a file other people and devices can import. To restrict
the shortcut to people who have you in Contacts, use
`--mode people-who-know-me` instead.

Do not edit `Clean Link.shortcut` after signing. Edit the XML source, rebuild,
and sign a new output.

## Install on macOS

Open the signed file and approve **Add Shortcut**:

```sh
open "Clean Link.shortcut"
```

Confirm that the installed name is exactly `Clean Link`:

```sh
shortcuts list | grep -F "Clean Link"
```

### Install automatic clipboard monitoring

The monitor recognizes complete `http://` and `https://` URLs only. Ordinary
text, files, images, and other URL schemes are ignored. It absorbs the clipboard
change made by the shortcut so it cannot create a loop.

Apple command-line developer tools are required to compile the small native
Objective-C program. If `clang` is unavailable, install them first:

```sh
xcode-select --install
```

Then install the per-user LaunchAgent:

```sh
cd macos-clipboard-monitor
./install.sh
```

No `sudo` is needed. The monitor starts immediately and at future logins.

Inspect its log:

```sh
tail -f "$HOME/Library/Application Support/CleanLink/monitor.log"
```

Remove it:

```sh
cd macos-clipboard-monitor
./uninstall.sh
```

## Install on iPhone or iPad

Use either method:

1. AirDrop `Clean Link.shortcut` to the device, or save it in iCloud Drive and
   tap the file in Files.
2. If Shortcuts iCloud Sync is enabled on both devices, import it on the Mac and
   wait for **Clean Link** to appear on the iPhone or iPad.

Review the actions, then tap **Add Shortcut**.

## Enable Clean Link in the iOS Share Sheet

The built file contains `WFWorkflowTypes = ActionExtension`, which requests
Share Sheet support. Verify the device-side setting after importing:

1. Open **Shortcuts** on the iPhone or iPad.
2. Open **Clean Link** in the shortcut editor.
3. Open the shortcut's **Details** screen.
4. Turn on **Show in Share Sheet**.
5. Configure the accepted input types as **URLs** and **Text**, then tap **Done**.

To run it, share a webpage or selected link, scroll through the action list, and
tap **Clean Link**. The shortcut copies the cleaned URL; switch to Messages or
another app and paste.

### Put it ahead of More

iOS controls Share Sheet visibility and ordering separately for each source app.
The shortcut cannot force this preference during import.

From Safari—or each other app where you want quick access:

1. Open a webpage and tap **Share**.
2. If Clean Link is in the horizontal options row, swipe left, tap **More**, then
   tap **Edit**. Enable Clean Link, add it to **Favorites**, and drag it into the
   desired position.
3. If Clean Link is in the lower actions list, scroll to **Edit Actions**, add
   Clean Link to **Favorites**, and reorder it.
4. Tap **Done**.

Apple notes that Share menu customization applies only to the app where it was
configured, so repeat this in other apps as needed.

If Clean Link is absent entirely, recheck **Show in Share Sheet** and verify the
shared item is a URL or text. Shortcuts whose accepted input does not match the
current item are intentionally hidden by iOS.

## Development viewer

Open `Clean Link Viewer.html` in a browser. It starts with the current workflow
already rendered. Use **Open source plist** or drag an edited XML plist onto the
page to inspect another version.

## Apple documentation

- [Launch a shortcut from another app on iPhone or iPad](https://support.apple.com/guide/shortcuts/apd163eb9f95/ios)
- [Customize sharing options on iPhone](https://support.apple.com/guide/iphone/iphc572ca489/ios)
- [Understanding input types in Shortcuts](https://support.apple.com/guide/shortcuts/apd7644168e1/ios)
