#!/usr/bin/env bash
# Carles custom theme — rounded "pill" segments separated by transparent gaps (bash port)

export VIRTUAL_ENV_DISABLE_PROMPT=1

# Colors as "R;G;B" — 24-bit, wrapped in \[\e[...m\] so bash knows they take no width
_C_FIRST='85;140;182'
_C_SECOND='134;187;216'
_C_THIRD='117;142;79'
_C_FOURTH='201;122;65'
_C_TEXT='0;0;0'

_FG_OK='\[\e[38;2;165;240;228m\]'
_FG_ERR='\[\e[38;2;255;85;85m\]'
_RESET='\[\e[0m\]'

# Nerd Font glyphs (UTF-8 encoded for bash 3.2 compatibility)
_CAP_LEFT=$'\xEE\x82\xB6'         # U+E0B6
_CAP_RIGHT=$'\xEE\x82\xB4'        # U+E0B4
_ICON_CLOCK=$'\xEF\x80\x97'       # U+F017
_ICON_FOLDER=$'\xF3\xB0\x89\x96'  # U+F0256
_ICON_VENV=$'\xEF\x91\x90'        # U+F450
_ICON_BRANCH=$'\xEE\x9C\xA5'      # U+E725

# One rounded segment. The caps are drawn in the segment color on the
# terminal's own background, so the corners and gaps stay transparent.
# Usage: _carles_segment "R;G;B" "content"
_carles_segment() {
  local fg="\\[\\e[38;2;$1m\\]" bg="\\[\\e[48;2;$1m\\]" text="\\[\\e[38;2;${_C_TEXT}m\\]"
  printf '%s' "${_RESET}${fg}${_CAP_LEFT}${bg}${text}$2${_RESET}${fg}${_CAP_RIGHT}${_RESET}"
}

_omb_theme_PROMPT_COMMAND() {
  local last_status=$?
  local PR=""

  # Time segment — strip leading zero from hours
  PR+=$(_carles_segment "$_C_FIRST" "${_ICON_CLOCK} $(date '+%-H:%M:%S')")

  # Venv segment
  if [[ -n "${VIRTUAL_ENV:-}" ]]; then
    PR+=" $(_carles_segment "$_C_SECOND" "${_ICON_VENV} $(basename "$VIRTUAL_ENV")")"
  fi

  # Dir + Git
  local branch
  branch=$(git symbolic-ref --short HEAD 2>/dev/null)

  if [[ -n "$branch" ]]; then
    local dirty=""
    if [[ -n $(git status --porcelain 2>/dev/null) ]]; then
      dirty=" ●"
    fi
    PR+=" $(_carles_segment "$_C_THIRD" "${_ICON_FOLDER} \\W")"
    PR+=" $(_carles_segment "$_C_FOURTH" "${_ICON_BRANCH} ${branch}${dirty}")"
  else
    PR+=" $(_carles_segment "$_C_FOURTH" "${_ICON_FOLDER} \\W")"
  fi

  # Status icon
  if [[ $last_status -eq 0 ]]; then
    PR+=" ${_FG_OK}✓${_RESET} "
  else
    PR+=" ${_FG_ERR}✗${_RESET} "
  fi

  PS1="$PR"
}

_omb_util_add_prompt_command _omb_theme_PROMPT_COMMAND
