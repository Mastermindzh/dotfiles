#!/bin/bash
# This script forces the 0.0.0.0 binding
export OLLAMA_HOST="0.0.0.0"
exec /opt/homebrew/bin/ollama serve "$@"