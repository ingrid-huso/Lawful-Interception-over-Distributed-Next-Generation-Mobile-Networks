#!/bin/bash
# === CONFIGURATION ===
PORT=34567
ALLOWED_IPS="127.0.0.1;10.45.0.0/32;172.22.0.0/24"
# === PRELIMINARY CHECK ===
if pgrep -x "pulseaudio" > /dev/null; then
  echo "[INFO] A PulseAudio server is already running. That's fine if it's managed by PipeWire."
else
  echo "[WARNING] No active PulseAudio server. The desktop might not have audio."
fi
echo "[INFO] Starting standalone PulseAudio instance on TCP port $PORT..."
echo "[INFO] Allowed ACLs: $ALLOWED_IPS"
echo
# === START PULSEAUDIO TCP IN FOREGROUND ===
pulseaudio --daemonize=no \
  --exit-idle-time=-1 \
  --disable-shm=yes \
  --load="module-native-protocol-tcp port=$PORT auth-ip-acl=$ALLOWED_IPS auth-anonymous=1" \
  --log-target=stderr
