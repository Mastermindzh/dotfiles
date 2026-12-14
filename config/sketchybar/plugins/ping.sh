#!/bin/bash
# average of 3 pings in ms
ping=$(ping -c 3 8.8.8.8 2>/dev/null | tail -1 | awk '{print $4}' | cut -d '/' -f 2 | cut -f1 -d'.')
sketchybar --set "$NAME" label="${ping:--}"
