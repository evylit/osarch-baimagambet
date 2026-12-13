#!/usr/bin/env bash
# bandit.sh - connect to a level of the OverTheWire Bandit wargame.
#
# Usage: ./bandit.sh LEVEL [COMMAND...]
#   LEVEL    level number (0, 1, 2, ...)
#   COMMAND  optional command to run on the server instead of an
#            interactive shell, e.g. ./bandit.sh 5 'ls -la inhere'
#
# The password for the level is asked for by ssh itself, so it is
# never stored in this script or in the shell history.

set -euo pipefail

readonly HOST="bandit.labs.overthewire.org"
readonly PORT=2220

usage() {
    echo "Usage: $(basename "$0") LEVEL [COMMAND...]" >&2
    echo "  LEVEL must be a whole number, e.g. $(basename "$0") 5" >&2
}

if [[ $# -lt 1 ]]; then
    echo "Error: no level number given." >&2
    usage
    exit 1
fi

level="$1"
shift

if ! [[ "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: '$level' is not a number." >&2
    usage
    exit 2
fi

# Strip leading zeros so "05" becomes "bandit5", not "bandit05".
level=$((10#$level))

echo "Connecting to bandit${level}@${HOST} on port ${PORT}..." >&2
exec ssh -p "$PORT" "bandit${level}@${HOST}" "$@"
