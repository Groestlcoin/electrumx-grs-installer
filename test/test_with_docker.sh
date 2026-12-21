#!/bin/bash
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG="/tmp/electrumx-grs-installer-test-$$.log"
echo "docker run -e IMAGE=$IMAGE -v $REPO_DIR:/tmp/electrumx-grs-installer $IMAGE /tmp/electrumx-grs-installer/test/test.sh"
docker run --rm -e IMAGE="$IMAGE" -v "$REPO_DIR:/tmp/electrumx-grs-installer" "$IMAGE" /tmp/electrumx-grs-installer/test/test.sh 2>&1 | tee "$LOG"
if grep -q "required envvar" "$LOG"; then
    echo "Success"
    exit 0
fi
exit 1
