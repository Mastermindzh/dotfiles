#!/bin/bash
# Swap control and command on all connected keyboards so they work like on linux:
# ctrl does the app shortcuts (copy, new tab, ...) and super/win (now ctrl) is the aerospace mod.
# Not persistent: aerospace runs this on startup, rerun it (swapctrlcmd) after plugging in a keyboard.
# Undo: hidutil property --set '{"UserKeyMapping":[]}'

hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x7000000E0,"HIDKeyboardModifierMappingDst":0x7000000E3},
  {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E0},
  {"HIDKeyboardModifierMappingSrc":0x7000000E4,"HIDKeyboardModifierMappingDst":0x7000000E7},
  {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E4}
]}' >/dev/null
