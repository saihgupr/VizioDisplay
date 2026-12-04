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

Omit the value to read a setting, pass one to write it.

### Power

| Command | What it does |
| --- | --- |
| `on` / `wake` | Wake the panel; powers the TV on if it is fully off |
| `off` / `blank` | Blank the panel instantly, TV stays on and audio keeps playing |
| `status` | Print `on` or `off` |
| `summary` | Power, input, volume, mute and backlight in one call |
| `power-on` | Full TV power on (slow boot) |
| `power-off` | Full TV standby (slow boot next time) |
| `toggle` | Press power |
| `restart` | Power off, wait, power on — quick, no full boot |
| `reboot` | Vizio's own "Reboot TV": soft power cycle, shows the logo |

### Picture

| Command | Range |
| --- | --- |
| `backlight` | 0–100 |
| `contrast` | 0–100 |
| `brightness` | 0–100 |
| `color` | 0–100 |
| `sharpness` | 0–100 |
| `tint` | -32–32 |
| `gamma` | 1.8, 2.0, 2.1, 2.2, 2.4 |
| `color-temperature` | normal, cool, computer |
| `picture-mode` | calibrated, calibrated dark, vivid, game, computer |
| `auto-brightness` | off, low, medium, high |

List values are matched case-insensitively, and the script resolves them
against the set's own option list. That matters because this firmware
validates literally — its default reads back as `Normal*` or `Calibrated*`,
with the `*` included, and `normal` alone is rejected by the TV.

### Input and audio

| Command | What it does |
| --- | --- |
| `input` | Print the current input |
| `input list` | List inputs and their names |
| `input <name>` | Switch, e.g. `input HDMI-2` |
| `input next` | Cycle to the next input (errors if the set ignores it) |
| `volume` | Print the level |
| `volume <0-100>` | Set the level |
| `vol+` / `vol-` | Step the volume |
| `mute` | Print mute state |
| `mute on` / `off` / `toggle` | Mute, unmute, or flip |
| `app list` | List SmartCast apps |
| `app <name>` | Launch one |
| `sleep` | Print the sleep timer |
| `sleep off\|30\|60\|90\|120\|180` | Set it |

### Anything else

| Command | What it does |
| --- | --- |
| `raw <category> <setting> [value]` | Read or write any exposed setting, e.g. `raw audio volume_leveling Off` |
| `doctor` | Check vizaio, the pairing, and whether the TV answers |
| `--version` | Print the script version |
| `help` | Usage |

## Shell completion

Bash and zsh completions are in `completions/`. Source one from your shell
startup file:

```sh
# bash
source /path/to/VizioDisplay/completions/vizio-display.bash

# zsh — loads the same definitions through bashcompinit
source /path/to/VizioDisplay/completions/vizio-display.zsh
```

With [bash-completion](https://github.com/scop/bash-completion) installed, run
this from the clone instead and completion loads on demand:

```sh
ln -s "$PWD/completions/vizio-display.bash" \
  ~/.local/share/bash-completion/completions/vizio-display
```

It completes the commands, plus the arguments with a fixed set: `input`,
`mute`, `sleep`, `app`, `gamma`, `color-temperature`, `picture-mode`,
`auto-brightness` and the `raw` categories.

## JSON output

Read commands accept `--json` as their first argument:

```sh
vizio-display --json summary
# {"power":"on","input":"HDMI-1","volume":0,"mute":"Off","backlight":100}
```

`status` is deliberately unchanged and still prints just `on` or `off`, so
scripts that compare against that string keep working.

## Home Assistant and Keyboard Maestro

`status` prints a bare `on` or `off` so the set can be a binary sensor, and
`--json summary` gives one object with everything else:

```yaml
# configuration.yaml
command_line:
  - binary_sensor:
      name: Vizio Display
      command: "/usr/local/bin/vizio-display status"
      payload_on: "on"
      payload_off: "off"
      device_class: power
      scan_interval: 30

shell_command:
  vizio_display_on: "/usr/local/bin/vizio-display on"
  vizio_display_off: "/usr/local/bin/vizio-display off"
```

Those commands run without your login `PATH` or `HOME`, so install vizaio where
the script finds it (`~/.local/bin/vizaio` for the user Home Assistant runs as)
or set `VIZAIO` to its path.

For Keyboard Maestro, an **Execute Shell Script** action running
`/usr/local/bin/vizio-display on` — or `off` — is the whole macro. The entries
under [Used by](#used-by) do exactly that.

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

## Troubleshooting

`vizio-display doctor` is the first thing to run: it checks vizaio, the saved
alias, the pairing and whether the TV answers at all.

**Pairing fails, or every command returns an auth error.** The set only accepts
pairing while it is fully on, not in standby, and the PIN expires if you leave
it too long. `vizio-display power-on`, wait for the panel, then pair again with
`vizaio pair interactive <tv-ip> --save-as vizio`. A firmware update can
invalidate a saved token, and re-pairing is the fix.

**Commands come back `BUSY`, or nothing happens.** SmartCast queues keypresses,
so several `vol+` in a row stack up and start colliding. Absolute writes go
through the settings API instead: `volume 20` is one idempotent round trip.

**`input next` says the set ignored it.** That is the TV dropping a remote
keypress, not a broken install. Inputs owned by a streaming app — the Google TV
and SmartCast ones especially — swallow `KEYLIST` navigation. Use
`input HDMI-2`, which switches through the input API and always works.

**`reboot` prints a connection error.** Expected: the socket dies mid-request
as the set goes down. The command still waits for it to stop answering and to
come back, and only then reports.

**Backlight drifts below 100.** Auto Brightness Control turns back on after a
picture-mode change or a factory reset, and starts dimming on its own.
`vizio-display auto-brightness off` then `backlight 100`; see
[Keeping the backlight at 100%](#keeping-the-backlight-at-100).

**`vizio-display: vizaio not found at ...`.** vizaio is somewhere else. Install
it with `pipx install 'vizaio[cli]'` or point at it with
`VIZAIO=/path/to/vizaio`.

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
