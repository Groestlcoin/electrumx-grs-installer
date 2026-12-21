#!/bin/sh
set -e

cd /tmp/electrumx-grs-installer/

if [ -e "./test/preinstall/$IMAGE" ]; then
    "./test/preinstall/$IMAGE"
fi
./install.sh

# electrumx_server should be installed and fail only because the required
# environment variables are not set when running it directly.
# Note: electrumx_server exits with status 0 even on configuration errors,
# so verify its output instead of the exit code.
set +e
output=$(electrumx_server 2>&1)
set -e
printf '%s\n' "$output"
printf '%s\n' "$output" | grep -q "required envvar DB_DIRECTORY not set"
