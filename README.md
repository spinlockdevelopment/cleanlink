# Clean Link

Clean Link removes common tracking parameters from shared or copied web links
while preserving useful query parameters and URL fragments.

- **iPhone and iPad:** Share a link, tap **Clean Link**, switch to Messages or
  another app, and paste.
- **macOS:** The optional clipboard monitor cleans copied web links
  automatically in the background.

## Quick install

On a Mac signed into iCloud:

```sh
git clone https://github.com/spinlockdevelopment/cleanlink.git
cd cleanlink
./build.sh
```

The build script validates, builds, and signs the shortcut, then opens the
signed result in Shortcuts. Click **Add Shortcut** when macOS asks.

The finished file is:

```text
dist/Clean Link.shortcut
```

## Install on iPhone or iPad

In Finder, open the repository's `dist` folder, right-click
`Clean Link.shortcut`, and choose **Share → AirDrop**. Select the mobile device,
then open the received shortcut and tap **Add Shortcut**.

On the device, open **Shortcuts → Clean Link → Details** and confirm
**Show in Share Sheet** is enabled with **URLs** and **Text** as accepted input.
If Clean Link is under **Share → More**, use **More → Edit** to enable it, add it
to Favorites, and reorder it. Share Sheet ordering is managed by iOS per app.

## Automatic cleaning on macOS

After importing Clean Link on the Mac:

```sh
./macos-clipboard-monitor/install.sh
```

The small native monitor starts immediately and at login. Remove it with:

```sh
./macos-clipboard-monitor/uninstall.sh
```

## Ask an AI agent to install it

Give this repository URL to your preferred AI coding agent:

```text
https://github.com/spinlockdevelopment/cleanlink.git
```

Then ask:

> Clone this repository on my Mac, run `./build.sh`, and help me approve the
> Clean Link import in Shortcuts. If I want automatic macOS clipboard cleaning,
> also run `./macos-clipboard-monitor/install.sh` after the shortcut is imported.
> Show me the signed file in `dist` so I can AirDrop it to my iPhone or iPad.

The agent can perform the build and open the import, but Apple may still require
you to approve the Shortcuts import or sign into iCloud interactively.

For build options, manual commands, signing details, and troubleshooting, see
[build.md](build.md).
