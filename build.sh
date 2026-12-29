#!/usr/bin/env bash
set -euo pipefail
EXPECTED="${1:-Hello - Heading B}"
TAG=$(git rev-parse --short HEAD)
IMAGE="parthiban-app:$TAG"
NAME="validate-$TAG"

docker build -t "$IMAGE" .
trap 'docker rm -f "$NAME" >/dev/null 2>&1 || true' EXIT
docker run -d --name "$NAME" -p 127.0.0.1:8095:80 "$IMAGE"

PAGE=""
for i in $(seq 1 15); do
  PAGE=$(curl -fsS http://127.0.0.1:8095) && break
  sleep 1
done

if grep -qF "<h1>$EXPECTED</h1>" <<< "$PAGE"; then
  echo "PASS: $IMAGE heading = $EXPECTED"
else
  echo "FAIL: expected heading '$EXPECTED' not found"
  exit 1
fi
