# VizioDisplay

Bash CLI for a Vizio TV over SmartCast. One command for waking the TV,
blanking the panel while audio keeps playing, pinning the backlight, and doing
a real reboot.

Thin wrapper around [vizaio](https://github.com/raman325/vizaio), so anything
vizaio can do is still available underneath.

Written against a Vizio E-series. Other SmartCast sets generally work, but the
settings paths differ by firmware — see [restart vs reboot](#restart-vs-reboot).

## Requirements

- Python 3 and [pipx](https://pipx.pypa.io)
- `vizaio` on PATH — `pipx install 'vizaio[cli]'`

## Setup

1. Put the TV and this machine on the same network, then find the set:

   ```sh
   vizaio discover
   ```

2. Pair with it. The TV displays a PIN; enter it when prompted. `--save-as`
   stores the device under the alias this script looks for:

   ```sh
   vizaio pair interactive <tv-ip> --save-as vizio
   ```

   That writes the token to vizaio's config — `~/Library/Application Support/vizaio/config.toml`
   on macOS, `~/.config/vizaio/config.toml` on Linux — mode 0600:

   ```toml
   [devices.vizio]
   host = "<tv-ip>:7345"
   device_type = "tv"
   auth_token = "<token>"
   ```

   Pair a second set under another alias and select it with `VIZIO_DEVICE`.

3. Link the script somewhere on your PATH:

   ```sh
   git clone https://github.com/saihgupr/VizioDisplay.git
   cd VizioDisplay
   ln -sfn "$PWD/vizio-display" ~/.local/bin/vizio-display
   ```

4. Check it:

   ```sh
   vizio-display status
   ```

## Commands

| Command | What it does |
| --- | --- |
| `on` / `wake` | Wake the panel; powers the TV on if it is fully off |
| `off` / `blank` | Blank the panel instantly, TV stays on and audio keeps playing |
| `status` | Print `on` or `off` |
| `backlight` | Print the backlight level (0–100) |
| `backlight <0-100>` | Set the backlight |
| `contrast` | Print the contrast level (0–100) |
| `contrast <0-100>` | Set the contrast |
| `auto-brightness` | Print the ambient-light sensor setting |
| `auto-brightness off\|low\|medium\|high` | Set it |
| `power-on` | Full TV power on (slow boot) |
| `power-off` | Full TV standby (slow boot next time) |
| `toggle` | Press power |
| `restart` | Power off, wait, power on — quick, no full boot |
| `reboot` | Vizio's own "Reboot TV": soft power cycle, shows the logo |
| `help` | Usage |

## Keeping the backlight at 100%

The set has an **Auto Brightness Control** ambient-light sensor
(`picture/auto_brightness_control`). While it is Low/Medium/High the TV
dials the backlight down on its own, which is why backlight drifts off 100.
Turn it off once and it stops fighting you:

```sh
vizio-display auto-brightness off
vizio-display backlight 100
```

`vizio-display backlight` reads the level back. The `picture/more_picture`
`backlight_control` item is local dimming, not the sensor; it is already Off.

`on`/`wake` also re-assert the pinned level after waking, because the set
re-evaluates picture settings across a power cycle.

## restart vs reboot

`restart` is just power off then on. With the TV in Quick Start mode that
resumes quickly and skips the boot.

`reboot` fires the TV's own Reboot TV menu action and waits for the set to drop
off and come back:

- newer firmware: `admin_and_privacy/soft_power_cycle`
- this E-series: `system/reset_and_admin/service_reset` (same item, legacy tree)

The socket dies mid-request while the TV reboots; that is expected and not
reported as a failure.

## Environment

- `VIZIO_DEVICE` — device alias to use instead of `vizio`
- `VIZAIO` — path to the `vizaio` binary
- `VIZIO_BACKLIGHT` — backlight level re-asserted after a wake (default
  `100`; set it empty to skip the re-assert)

## Used by

- Keyboard Maestro macros `Vizio Blacklight On` / `Vizio Blacklight Off`
- Home Assistant scripts `vizio_display_on` / `vizio_display_off`

## Support & Feedback

If you encounter any issues, bugs, or have feature requests, please [open an issue on GitHub](https://github.com/saihgupr/VizioDisplay/issues).

VizioDisplay is open-source and free. If you find it useful, consider giving it a star on GitHub or making a donation to support development!

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/saihgupr)
