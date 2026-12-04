# zsh completion for vizio-display.
#
# Reuses the bash definition through bashcompinit, so there is only one set of
# candidates to keep in sync. Source it from ~/.zshrc:
#   source /path/to/VizioDisplay/completions/vizio-display.zsh

autoload -Uz bashcompinit && bashcompinit
source "${${(%):-%x}:A:h}/vizio-display.bash"
