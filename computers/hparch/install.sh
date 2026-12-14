#!/bin/bash
MYPATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$MYPATH/../../install/common.sh"
linkConfig "$MYPATH/.xprofile" ~/.xprofile
