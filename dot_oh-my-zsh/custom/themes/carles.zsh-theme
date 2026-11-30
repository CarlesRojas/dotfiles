# Carles custom theme — rounded "pill" segments separated by transparent gaps

# Disable default virtualenv prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

# Colors
local C_FIRST="#558CB6"
local C_SECOND="#86BBD8"
local C_THIRD="#758E4F"
local C_FOURTH="#C97A41"

local C_TEXT="#000000"
local C_OK="#A5F0E4"
local C_ERR="#FF5555"

# Nerd Font glyphs (raw UTF-8 bytes, so they work before LANG is set)
CARLES_CAP_LEFT=$'\xEE\x82\xB6'         # U+E0B6
CARLES_CAP_RIGHT=$'\xEE\x82\xB4'        # U+E0B4
CARLES_ICON_CLOCK=$'\xEF\x80\x97'       # U+F017
CARLES_ICON_VENV=$'\xEF\x91\x90'        # U+F450
CARLES_ICON_FOLDER=$'\xF3\xB0\x89\x96'  # U+F0256
CARLES_ICON_BRANCH=$'\xEE\x9C\xA5'      # U+E725

# One rounded segment. The caps are drawn in the segment color on the
# terminal's own background, so the corners and gaps stay transparent.
# Usage: $(carles_segment $color "content")
carles_segment() {
  echo "%{%k%F{$1}%}$CARLES_CAP_LEFT%{%K{$1}%F{$C_TEXT}%}$2%{%k%F{$1}%}$CARLES_CAP_RIGHT%{%f%}"
}

carles_venv_prompt() {
  if [[ -n "$VIRTUAL_ENV" ]]; then
    echo " $(carles_segment $C_SECOND "$CARLES_ICON_VENV $(basename "$VIRTUAL_ENV")")"
  fi
}

carles_git_prompt() {
  local branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  if [[ -n "$branch" ]]; then
    local dirty=""
    if [[ -n $(git status --porcelain 2>/dev/null) ]]; then
      dirty=" ●"
    fi
    echo " $(carles_segment $C_THIRD "$CARLES_ICON_FOLDER %1~") $(carles_segment $C_FOURTH "$CARLES_ICON_BRANCH $branch$dirty")"
  else
    echo " $(carles_segment $C_FOURTH "$CARLES_ICON_FOLDER %1~")"
  fi
}

PROMPT='$(carles_segment $C_FIRST "$CARLES_ICON_CLOCK %*")$(carles_venv_prompt)$(carles_git_prompt)%{%f%k%} %(?.%{%F{$C_OK}%}✓.%{%F{$C_ERR}%}✗%{%f%}) '

RPROMPT=''
