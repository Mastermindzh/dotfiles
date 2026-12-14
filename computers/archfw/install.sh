#!/bin/bash
MY_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$MY_PATH/../../install/common.sh"

# custom (laptop specific) bashrc thingies :)
linkConfig "$MY_PATH/.bashrc" ~/.custom
