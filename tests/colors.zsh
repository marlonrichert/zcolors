#!/bin/zsh
emulate -L zsh
setopt err_exit no_unset pipe_fail

local root=${0:A:h:h}
local -i checks=0

check_grep_color() {
  local input=$1 expected=$2 actual
  actual=$(zsh -c 'eval "$0"; print -r -- "$GREP_COLOR"' \
    "$(zsh "$root/zcolors" "bd=$input")")
  (( ++checks ))
  if [[ $actual != "$expected" ]]; then
    print -u2 -- "FAIL bd=$input: expected <$expected>, got <$actual>"
    exit 1
  fi
}

# The two standard palettes and attributes are preserved.
check_grep_color '00;01' '00;01'
check_grep_color '38;5;0' '30'
check_grep_color '38;5;8' '90'

# xterm cube colors map to the nearest normal/bright ANSI color.
check_grep_color '38;5;16' '30'
check_grep_color '38;5;21' '34'
check_grep_color '38;5;46' '92'
check_grep_color '38;5;196' '91'
check_grep_color '38;5;231' '97'

# Backgrounds and mixed foreground/background sequences are handled.
check_grep_color '48;5;196' '101'
check_grep_color '1;38;5;196;48;5;21' '1;91;44'

# Grayscale and direct-color sequences are not broken by the mapper.
check_grep_color '38;5;232' '30'
check_grep_color '38;2;1;2;3' '38;2;1;2;3'

print -- "zcolors color tests passed ($checks cases)."
