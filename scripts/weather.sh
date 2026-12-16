#!/bin/bash
# Prints "<icon> <temperature>" for polybar and sketchybar. wttr's plain text symbol (%x) is mapped
# to a nerd font weather icon, its own format=1 output uses emoji.
# USAGE: weather.sh [location]

location=${1:-oss}
IFS='|' read -r symbol temp < <(curl -s --max-time 10 "wttr.in/$location?format=%x|%t" | grep -v 'Unknown location')
[[ -n $temp ]] || exit 0

case $symbol in
o) icon='\356\214\215' ;;               # sunny
m) icon='\356\214\202' ;;               # partly cloudy
mm | mmm) icon='\356\214\222' ;;        # cloudy
=) icon='\356\214\223' ;;               # fog
*'!'*) icon='\356\214\235' ;;           # thunder
*'*'*) icon='\356\214\232' ;;           # snow
. | / | x | x/) icon='\356\214\231' ;;  # light rain / sleet showers
*/*) icon='\356\214\230' ;;             # (heavy) rain
*) icon='\356\215\264' ;;               # unknown
esac

# octal escapes for bash 3.2 (macOS)
printf "$icon %s\n" "$temp"
