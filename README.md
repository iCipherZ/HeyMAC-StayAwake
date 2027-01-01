# Stay Awake

A tiny macOS menu bar switch that keeps your Mac awake.

Click the cup to turn it on, and click again to turn it off.

| Icon | Meaning |
|---|---|
| Outlined cup | Off: your Mac sleeps as normal |
| Filled cup | On: your Mac stays awake |

Right-click (or Control-click) the cup for options:

- **Keep Screen On Too**: on by default. Turn it off to let the screen sleep while the Mac keeps working.
- **Open at Login**: off by default.
- **Quit**: closes the app and lets your Mac sleep normally.

## Install

You need macOS 14 or later and Apple's command line tools (`xcode-select --install`).

```bash
git clone https://github.com/iCipherZ/HeyMAC-StayAwake.git
cd HeyMAC-StayAwake
./build.sh
open ~/Applications/"Stay Awake.app"
```

`build.sh` compiles the app and puts it in `~/Applications`, replacing any earlier copy.

## Good to know

- Closing the lid or choosing Sleep from the Apple menu still puts the Mac to sleep.
- The switch always starts off when the app opens.
- It makes no network requests and collects no data.

## How it works

One Swift file, `main.swift`, with no dependencies. It holds a macOS power assertion (`IOPMAssertionCreateWithName`) while the switch is on. To see it, run `pmset -g assertions`.

To test the switch:

```bash
~/Applications/"Stay Awake.app"/Contents/MacOS/StayAwake --test
```

## Uninstall

Turn off **Open at Login**, choose **Quit**, then delete `~/Applications/Stay Awake.app`.

## License

[MIT](LICENSE)
