#!/bin/sh
set -eu
cd "$(dirname "$0")"
python3 -B scripts/build_website.py
exec python3 -m http.server 4000 --bind 127.0.0.1 --directory build
