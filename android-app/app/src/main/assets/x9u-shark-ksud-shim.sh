#!/system/bin/sh

D=/data/local/tmp/x9u-shark61269
ROOT_STAGE="$D/x9u-shark-root-stage.sh"

if [ "$(id -u)" -ne 0 ]; then
  echo "[shim] refusing handoff without uid 0"
  exit 1
fi
if [ "$1" != "late-load" ]; then
  echo "[shim] unsupported operation"
  exit 2
fi
if [ ! -r "$ROOT_STAGE" ]; then
  echo "[shim] restricted root stage is missing"
  exit 3
fi

echo "[shim] redirecting Shark root handoff to the restricted app broker"
exec /system/bin/sh "$ROOT_STAGE"
