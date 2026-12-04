# bash completion for vizio-display.
#
# Source it from a shell startup file:
#   source /path/to/VizioDisplay/completions/vizio-display.bash
#
# or link it into bash-completion so it loads on demand:
#   ln -s "$PWD/completions/vizio-display.bash" \
#     ~/.local/share/bash-completion/completions/vizio-display

_vizio_display() {
  local cur base cmd opts line
  COMPREPLY=()

  cur="${COMP_WORDS[COMP_CWORD]}"

  # Find the command word, skipping an optional leading --json/-j.
  base=1
  if [ "${COMP_WORDS[1]-}" = "--json" ] || [ "${COMP_WORDS[1]-}" = "-j" ]; then
    base=2
  fi
  cmd="${COMP_WORDS[$base]-}"

  if [ "$COMP_CWORD" -eq "$base" ]; then
    opts="$(printf '%s\n' \
      on wake off blank status summary power-on power-off toggle restart reboot \
      backlight contrast brightness color sharpness tint gamma color-temperature \
      color_temp picture-mode picture_mode auto-brightness autobrightness input \
      volume vol+ vol- vol-up vol-down mute app sleep raw doctor help \
      --json --version)"
  elif [ "$COMP_CWORD" -eq $((base + 1)) ]; then
    case "$cmd" in
      input)  opts="$(printf '%s\n' list current next)" ;;
      mute)   opts="$(printf '%s\n' on off toggle)" ;;
      sleep)  opts="$(printf '%s\n' off 30 60 90 120 180)" ;;
      app)    opts="$(printf '%s\n' list)" ;;
      gamma)  opts="$(printf '%s\n' 1.8 2.0 2.1 2.2 2.4)" ;;
      color-temperature|color_temp)
        opts="$(printf '%s\n' normal cool computer)" ;;
      picture-mode|picture_mode)
        opts="$(printf '%s\n' calibrated "calibrated dark" vivid game computer)" ;;
      auto-brightness|autobrightness)
        opts="$(printf '%s\n' off low medium high)" ;;
      raw)
        opts="$(printf '%s\n' picture audio network timers closed_captions \
          devices system cast)" ;;
      *)      opts="" ;;
    esac
  else
    opts=""
  fi

  # One candidate per line throughout, and no compgen -W: it word-splits its
  # list, which would turn "calibrated dark" into two candidates.
  if [ -n "$opts" ]; then
    while IFS= read -r line; do
      case "$line" in
        "$cur"*) COMPREPLY+=("$line") ;;
      esac
    done <<EOF
$opts
EOF
  fi
}

complete -F _vizio_display vizio-display
