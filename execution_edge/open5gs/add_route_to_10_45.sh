#!/usr/bin/env bash
set -euo pipefail

PATTERN="${1:-^nr_ue_}"  # pattern for container names, e.g., ^nr_ue_
need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing: $1"; exit 1; }; }
need docker
need awk
need grep
need sed
need ip || true  # ip might not exist inside containers, but is needed on the host for 'ip route'
# ip on the host is mandatory for adding routes; the script uses sudo ip route

UE_CONTAINERS=$(docker ps --format '{{.Names}}' | grep -E "$PATTERN" || true)
[ -z "$UE_CONTAINERS" ] && { echo "[ERROR] No running containers match '$PATTERN'."; exit 1; }

for C in $UE_CONTAINERS; do
  echo "----"
  echo "[INFO] Container: $C"

  DOCKER_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$C" \
            | awk '{print $1}')
  if [ -z "$DOCKER_IP" ]; then
    echo "[WARN] Docker IP not found for $C, skipping."
    continue
  fi
  echo "[OK] Docker IP: $DOCKER_IP"

  # First, let's try ip (format: "<ifname> <cidr>")
  CMD="ip -4 -o addr show uesimtun* 2>/dev/null | awk '{print \$2, \$4}'"
  mapfile -t UE_LINES < <(docker exec "$C" sh -c "$CMD" || true)

  # If we get no results, let's try with ifconfig
  if [ "${#UE_LINES[@]}" -eq 0 ]; then
    echo "[DEBUG] 'ip' returned nothing, trying with ifconfig..."
    # ifconfig uesimtun* can fail if ifconfig is not present => silence errors
    IFOUT=$(docker exec "$C" sh -c "ifconfig 2>/dev/null || true")
    # extract blocks for uesimtun* interfaces
    # each block contains a line with 'uesimtunX' and another with 'inet ' or 'inet addr:'
    # extract IFACE + IP pairs
    UE_LINES=()
    # parsable: find lines that start with 'uesimtun' for the interface name
    while IFS= read -r line; do
      case "$line" in
        uesimtun*)
          IFACE=$(echo "$line" | awk '{print $1}' | tr -d :)
          # read the next line (inet could be on the same line or the next one)
          read -r maybe; echo "$maybe" > /tmp/_tmp_ifcfg_line 2>/dev/null || true
          # Search for "inet " with modern format or "inet addr:" legacy
          IP=$(echo "$maybe" | grep -oE 'inet (addr:)?([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)' \
              | grep -oE '([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)' || true)
          if [ -n "$IP" ]; then
            UE_LINES+=("$IFACE $IP/32")
          fi
          ;;
      esac
    done <<<"$IFOUT"
  fi

  if [ "${#UE_LINES[@]}" -eq 0 ]; then
    echo "[WARN] No uesimtun* found in $C (neither with ip nor with ifconfig)."
    continue
  fi

  FOUND=0
  for line in "${UE_LINES[@]}"; do
    IFACE=$(echo "$line" | awk '{print $1}')
    CIDR=$(echo "$line"  | awk '{print $2}')
    IP=${CIDR%%/*}
    if [[ "$IP" =~ ^10\.45\. ]]; then
      FOUND=1
      echo "[OK] $C: $IFACE -> $IP (adding /32 route via $DOCKER_IP)"
      sudo ip route replace "$IP/32" via "$DOCKER_IP"
      ip route get "$IP" || true
    else
      echo "[SKIP] $C: $IFACE -> $IP (not a 10.45.* address)"
    fi
  done

  if [ $FOUND -eq 0 ]; then
    echo "[WARN] In $C, no 10.45.* IP found on uesimtun* interfaces."
    printf '        %s\n' "${UE_LINES[@]}"
  fi

done

echo "----"
echo "[DONE] /32 routes added for all 10.45.* found."
