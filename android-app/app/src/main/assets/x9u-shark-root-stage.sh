#!/system/bin/sh

D=/data/local/tmp/x9u-shark61269
BROKER="$D/x9u-shark-root-broker.sh"
READY="$D/root.ready"
LOG="$D/root.broker.log"
EXPECTED_KERNEL=6.12.69-android16-6-g5fd39602326e-ab16372235-4k

echo "[stage] uid=$(id -u) context=$(cat /proc/self/attr/current 2>/dev/null)"
if [ "$(id -u)" -ne 0 ]; then
  echo "[stage] refusing broker start without uid 0"
  exit 1
fi
if [ "$(cat /sys/fs/selinux/enforce 2>/dev/null)" != "0" ]; then
  echo "[stage] refusing broker start while SELinux is enforcing"
  exit 1
fi
if [ ! -r "$BROKER" ]; then
  echo "[stage] restricted broker is missing"
  exit 1
fi

rm -f "$READY"
X9U_BROKER_HOME="$D" X9U_EXPECTED_KERNEL="$EXPECTED_KERNEL" \
  /system/bin/sh "$BROKER" </dev/null >"$LOG" 2>&1 &
BROKER_PID=$!
I=0
while [ "$I" -lt 150 ]; do
  if [ -f "$READY" ]; then
    echo "[stage] restricted root broker ready pid=$BROKER_PID"
    echo ROOT_BROKER_OK
    exit 0
  fi
  if ! kill -0 "$BROKER_PID" 2>/dev/null; then
    echo "[stage] broker exited before becoming ready"
    cat "$LOG" 2>/dev/null
    exit 1
  fi
  sleep 0.1
  I=$((I + 1))
done

echo "[stage] broker readiness timed out"
exit 1
