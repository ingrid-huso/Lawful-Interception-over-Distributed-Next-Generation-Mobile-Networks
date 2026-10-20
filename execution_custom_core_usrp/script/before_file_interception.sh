#!/bin/bash
set -euo pipefail

C1=nr_ue_1
C2=nr_ue_2

UE1_IP="10.46.0.2"
UE2_IP="10.46.0.3"

UE1_GW_FALLBACK="10.46.0.1"
UE2_GW_FALLBACK="10.46.0.4"

IF0=wwan0
IF1=wwan1

get_ip_cidr() { ip -4 -o addr show dev "$1" 2>/dev/null | awk '{print $4}' | head -n1; }
get_ip_only() { get_ip_cidr "$1" | cut -d/ -f1; }

# Robust GW: prefer default filtered by dev, else try route-get with oif
get_gw() {
  local dev="$1"
  local gw=""
  gw=$(ip -4 route show default 2>/dev/null | awk -v d="$dev" '$0 ~ (" dev " d " ") {print $3; exit}') || true
  if [[ -z "$gw" ]]; then
    gw=$(ip -4 route get 1.1.1.1 oif "$dev" 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="via"){print $(i+1); exit}}') || true
  fi
  echo "$gw"
}

need_root() {
  if [[ $EUID -ne 0 ]]; then
    echo "[!] Run as root: sudo $0"
    exit 1
  fi
}
need_root

PID1=$(docker inspect -f "{{.State.Pid}}" "$C1")
PID2=$(docker inspect -f "{{.State.Pid}}" "$C2")

IP0_CIDR=$(get_ip_cidr "$IF0"); IP0=$(get_ip_only "$IF0"); GW0=$(get_gw "$IF0")
IP1_CIDR=$(get_ip_cidr "$IF1"); IP1=$(get_ip_only "$IF1"); GW1=$(get_gw "$IF1")

# fallback known gateways if missing
[[ -z "$GW0" && "$IP0" == "$UE1_IP" ]] && GW0="$UE1_GW_FALLBACK"
[[ -z "$GW1" && "$IP1" == "$UE2_IP" ]] && GW1="$UE2_GW_FALLBACK"

echo "[*] Host detected:"
echo "    $IF0: ${IP0_CIDR:-<no-ip>} gw=${GW0:-<no-gw>}"
echo "    $IF1: ${IP1_CIDR:-<no-ip>} gw=${GW1:-<no-gw>}"

# Decide mapping by IP (swap-safe)
if [[ "$IP0" == "$UE1_IP" ]]; then
  UE1_IF="$IF0"; UE1_GW="${GW0:-$UE1_GW_FALLBACK}"
  UE2_IF="$IF1"; UE2_GW="${GW1:-$UE2_GW_FALLBACK}"
elif [[ "$IP1" == "$UE1_IP" ]]; then
  UE1_IF="$IF1"; UE1_GW="${GW1:-$UE1_GW_FALLBACK}"
  UE2_IF="$IF0"; UE2_GW="${GW0:-$UE2_GW_FALLBACK}"
else
  echo "[!] Cannot identify UE1 by IP ($UE1_IP not found on $IF0/$IF1)."
  exit 1
fi

echo "[*] Mapping decided:"
echo "    UE1 -> $UE1_IF ($UE1_IP gw=$UE1_GW) -> $C1"
echo "    UE2 -> $UE2_IF ($UE2_IP gw=$UE2_GW) -> $C2"

# Avoid host keeping default routes on those devs (best-effort)
ip route del default dev "$UE1_IF" 2>/dev/null || true
ip route del default dev "$UE2_IF" 2>/dev/null || true

echo "[*] Moving interfaces into containers..."
ip link set "$UE1_IF" down 2>/dev/null || true
ip link set "$UE2_IF" down 2>/dev/null || true
ip link set "$UE1_IF" netns "$PID1"
ip link set "$UE2_IF" netns "$PID2"

echo "[*] Configuring UE1 inside netns (force /32 + routes)..."
nsenter -t "$PID1" -n bash -lc "
set -e
DEV='$UE1_IF'
IP='$UE1_IP'
GW='$UE1_GW'
PEER='$UE2_IP'

ip link set \"\$DEV\" up
ip -4 addr flush dev \"\$DEV\" || true
ip -4 route flush dev \"\$DEV\" 2>/dev/null || true

ip addr add \"\$IP/32\" dev \"\$DEV\"
ip route replace \"\$GW/32\" dev \"\$DEV\" scope link
ip route replace default via \"\$GW\" dev \"\$DEV\" onlink
ip route replace \"\$PEER/32\" via \"\$GW\" dev \"\$DEV\" onlink

echo '[UE1]'; ip -o -4 addr show dev \"\$DEV\"; ip -4 r
echo '[UE1 route get]'; ip -4 route get \"\$PEER\"
if ip -4 route get \"\$PEER\" | grep -q broadcast; then
  echo '[UE1] ERROR: still broadcast' >&2; exit 1
fi
"

echo "[*] Configuring UE2 inside netns (force /32 + routes)..."
nsenter -t "$PID2" -n bash -lc "
set -e
DEV='$UE2_IF'
IP='$UE2_IP'
GW='$UE2_GW'
PEER='$UE1_IP'

ip link set \"\$DEV\" up
ip -4 addr flush dev \"\$DEV\" || true
ip -4 route flush dev \"\$DEV\" 2>/dev/null || true

ip addr add \"\$IP/32\" dev \"\$DEV\"
ip route replace \"\$GW/32\" dev \"\$DEV\" scope link
ip route replace default via \"\$GW\" dev \"\$DEV\" onlink
ip route replace \"\$PEER/32\" via \"\$GW\" dev \"\$DEV\" onlink

echo '[UE2]'; ip -o -4 addr show dev \"\$DEV\"; ip -4 r
echo '[UE2 route get]'; ip -4 route get \"\$PEER\"
if ip -4 route get \"\$PEER\" | grep -q broadcast; then
  echo '[UE2] ERROR: still broadcast' >&2; exit 1
fi
"

echo "----------------------------------------------"
echo "[*] Final verification:"
docker exec "$C1" sh -lc "ip -4 route get $UE2_IP"
docker exec "$C2" sh -lc "ip -4 route get $UE1_IP"

echo "[OK] before_intercept_files completed."
echo "Next steps:"
echo "  1) ./intercept_all.sh"
echo "  2) ./receive_all.sh"
echo "  3) ./send_all.sh"
echo "  4) ./decipher_all.sh"

