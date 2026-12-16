#!/bin/bash
# shared by sketchybarrc and the plugins, colors from polybar's themes/aura.ini
# shellcheck disable=SC2034 # the variables are used by the scripts that source this file

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

BACKGROUND=0xff15141b
BACKGROUND_ALT=0xff3d375e
FOREGROUND=0xffedecee
ALERT=0xffff6767
DISABLED=0xff6d6d6d
ACCENT=0xff61ffca

WORKSPACES="1 2 3 4 5 6 7 8 9 10 11 12 13"

# the font awesome icons from the i3 workspace names (i3/config), octal for bash 3.2
ws_icon() {
  case $1 in
  1) printf '\357\211\251' ;;
  2) printf '\357\204\240' ;;
  3) printf '\357\204\241' ;;
  4) printf '\357\204\246' ;;
  5) printf '\357\201\274' ;;
  6) printf '\357\207\274' ;;
  7) printf '\357\201\204' ;;
  8) printf '\357\207\200' ;;
  9) printf '\357\207\227' ;;
  10) printf '\357\205\204' ;;
  11) printf '\357\204\210' ;;
  12) printf '\357\204\276' ;;
  13) printf '\357\204\233' ;;
  esac
}
