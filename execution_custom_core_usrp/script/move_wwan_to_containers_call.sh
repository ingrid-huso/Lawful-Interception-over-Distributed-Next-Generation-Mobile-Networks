sudo bash -lc '
set -euo pipefail
C1=nr_ue_1
C2=nr_ue_2
PID1=$(docker inspect -f "{{.State.Pid}}" "$C1")
PID2=$(docker inspect -f "{{.State.Pid}}" "$C2")
get_ip_cidr() { ip -4 -o addr show dev "$1" | awk "{print \$4}" | head -n1; }
get_ip_only()  { get_ip_cidr "$1" | cut -d/ -f1; }
# --- Robust GW: tries several methods but returns a SINGLE IP ---
get_gw() {
  local dev="$1"
  local gw=""
  # 1) default route explicitly associated with the dev (as before)
  gw=$(ip -4 route show default dev "$dev" 2>/dev/null | awk "{print \$3}" | head -n1 || true)
  # 2) if none found, take the global default route that uses that dev
  if [ -z "${gw:-}" ]; then
    gw=$(ip -4 route show default 2>/dev/null | awk -v d="$dev" "\$0 ~ (\" dev \" d \" \") {for(i=1;i<=NF;i++) if(\$i==\"via\") {print \$(i+1); exit}}" || true)
  fi
  # 3) fallback: route get forcing the dev (extracts "via X")
  if [ -z "${gw:-}" ]; then
    gw=$(ip -4 route get 1.1.1.1 dev "$dev" 2>/dev/null | awk "{for(i=1;i<=NF;i++) if(\$i==\"via\") {print \$(i+1); exit}}" || true)
  fi
  echo "${gw:-}"
}
# read host info
IF0=wwan0
IF1=wwan1
IP0_CIDR=$(get_ip_cidr "$IF0" || true); IP0=$(get_ip_only "$IF0" || true); GW0=$(get_gw "$IF0" || true)
IP1_CIDR=$(get_ip_cidr "$IF1" || true); IP1=$(get_ip_only "$IF1" || true); GW1=$(get_gw "$IF1" || true)
echo "[*] Host detected:"
echo "    $IF0: ${IP0_CIDR:-<no-ip>} gw=${GW0:-<empty>}"
echo "    $IF1: ${IP1_CIDR:-<no-ip>} gw=${GW1:-<empty>}"
# --- STATIC FALLBACKS (same behavior, but avoid empty GW) ---
# If gateway is missing, derive it from the UE IP seen on that interface.
# Customize here based on your topology.
if [ -z "${GW0:-}" ]; then
  case "${IP0:-}" in
    10.45.0.2) GW0="10.45.0.1" ;;
    10.45.0.3) GW0="10.45.0.4" ;;
  esac
fi
if [ -z "${GW1:-}" ]; then
  case "${IP1:-}" in
    10.45.0.2) GW1="10.45.0.1" ;;
    10.45.0.3) GW1="10.45.0.4" ;;
  esac
fi
# criterion: UE1 has IP 10.45.0.2
UE1_IP="10.45.0.2"
if [ "${IP0:-}" = "$UE1_IP" ]; then
  UE1_IF="$IF0"; UE1_CIDR="$IP0_CIDR"; UE1_GW="$GW0"
  UE2_IF="$IF1"; UE2_CIDR="$IP1_CIDR"; UE2_GW="$GW1"
elif [ "${IP1:-}" = "$UE1_IP" ]; then
  UE1_IF="$IF1"; UE1_CIDR="$IP1_CIDR"; UE1_GW="$GW1"
  UE2_IF="$IF0"; UE2_CIDR="$IP0_CIDR"; UE2_GW="$GW0"
else
  echo "[!] Cannot identify UE1 by IP ($UE1_IP not found on $IF0/$IF1). Aborting."
  exit 1
fi
echo "[*] Mapping decided:"
echo "    UE1 -> $UE1_IF ($UE1_CIDR gw=${UE1_GW:-<empty>}) -> $C1"
echo "    UE2 -> $UE2_IF ($UE2_CIDR gw=${UE2_GW:-<empty>}) -> $C2"
# same as before: if a GW is missing, stop (avoids setting a broken default route)
if [ -z "${UE1_GW:-}" ] || [ -z "${UE2_GW:-}" ]; then
  echo "[!] Gateway empty after detection."
  echo "    UE1_GW=${UE1_GW:-<empty>} (dev $UE1_IF)"
  echo "    UE2_GW=${UE2_GW:-<empty>} (dev $UE2_IF)"
  echo "    Tip: check host routes: ip -4 route show default; ip -4 route show dev $UE1_IF; ip -4 route show dev $UE2_IF"
  exit 1
fi
# prevent the host from taking the default route (exact same behavior)
ip route del default dev "$UE1_IF" 2>/dev/null || true
ip route del default dev "$UE2_IF" 2>/dev/null || true
# move (identical)
ip link set "$UE1_IF" netns "$PID1"
ip link set "$UE2_IF" netns "$PID2"
# restore config in the netns (identical)
nsenter -t "$PID1" -n bash -lc "
  set -e
  ip link set $UE1_IF up
  ip addr flush dev $UE1_IF || true
  ip addr add $UE1_CIDR dev $UE1_IF
  ip route replace default via $UE1_GW dev $UE1_IF
  echo \"[$C1]\"; ip -4 a show dev $UE1_IF; ip -4 r
"
nsenter -t "$PID2" -n bash -lc "
  set -e
  ip link set $UE2_IF up
  ip addr flush dev $UE2_IF || true
  ip addr add $UE2_CIDR dev $UE2_IF
  ip route replace default via $UE2_GW dev $UE2_IF
  echo \"[$C2]\"; ip -4 a show dev $UE2_IF; ip -4 r
"
echo "[*] Done."
'
