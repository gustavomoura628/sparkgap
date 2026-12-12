#!/usr/bin/env bash
# Start sparkgap and open it in the browser. Extra arguments go to server.py (for example --data-dir DIR).
here="$(cd "$(dirname "$0")" && pwd)"
exec python3 "$here/server.py" --open "$@"
