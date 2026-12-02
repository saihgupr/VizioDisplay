# VizioDisplay

Bash CLI for the Vizio E43-E2 (192.168.1.138) over SmartCast. One command for
waking the TV, blanking the panel while audio keeps playing, and doing a real
reboot.

Thin wrapper around [vizaio](https://github.com/raman325/vizaio).

## Requirements

- `vizaio` on PATH at `~/.local/bin/vizaio` — `pipx install 'vizaio[cli]'`
- A paired device alias, default `vizio`, in
  `~/Library/Application Support/vizaio/config.toml`:

  ```toml
  [devices.vizio]
  host = "192.168.1.138:7345"
  device_type = "tv"
  auth_token = "<token>"
  ```

  Pair with `vizaio pair --device vizio` if the alias is missing.

## Install

```sh
ln -sfn ~/Projects/CurrentProjects/VizioDisplay/vizio-display ~/.local/bin/vizio-display
```

## Commands

| Command | What it does |
| --- | --- |
| `on` / `wake` | Wake the panel; powers the TV on if it is fully off |
| `off` / `blank` | Blank the panel instantly, TV stays on and audio keeps playing |
| `status` | Print `on` or `off` |
| `power-on` | Full TV power on (slow boot) |
| `power-off` | Full TV standby (slow boot next time) |
| `toggle` | Press power |
| `restart` | Power off, wait, power on — quick, no full boot |
| `reboot` | Vizio's own "Reboot TV": soft power cycle, shows the logo |
| `help` | Usage |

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

## Used by

- Keyboard Maestro macros `Vizio Blacklight On` / `Vizio Blacklight Off`
- Home Assistant scripts `vizio_display_on` / `vizio_display_off`
