#!/bin/sh
set -e

cd /tmp/electrumx-grs-installer/

if [ -e "./test/preinstall/$IMAGE" ]; then
    "./test/preinstall/$IMAGE"
fi
./install.sh

# electrumx_server should be installed and fail only because the required
# environment variables are not set when running it directly.
set +e
output=$(electrumx_server 2>&1)
status=$?
set -e
printf '%s\n' "$output"
if [ "$status" -eq 0 ]; then
    echo "electrumx_server unexpectedly started without configuration" >&2
    exit 1
fi
printf '%s\n' "$output" | grep -q "required envvar DB_DIRECTORY not set"
