#!/usr/bin/env bash
set -euo pipefail

ASTERISK_IP="${ASTERISK_IP:?ASTERISK_IP mancante}"   # es. 172.22.0.16

# Disable rp_filter (asymmetric routing with tunnels)
sysctl -w net.ipv4.conf.all.rp_filter=0 >/dev/null 2>&1 || true
sysctl -w net.ipv4.conf.default.rp_filter=0 >/dev/null 2>&1 || true

# Read IP on uesimtun0/1
ip_uesimtun0="$(ip -4 -o addr show uesimtun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1 || true)"
ip_uesimtun1="$(ip -4 -o addr show uesimtun1 2>/dev/null | awk '{print $4}' | cut -d/ -f1 || true)"

ip_addr_ims=""; dev_ims=""; table_ims=""
ip_addr_internet=""; dev_internet=""; table_internet=""

# IMS=10.45.x.x, Internet=10.46.x.x
if [[ "${ip_uesimtun0:-}" =~ ^10\.45\. ]]; then
  ip_addr_ims="$ip_uesimtun0"; dev_ims="uesimtun0"; table_ims="rt_uesimtun0"
elif [[ "${ip_uesimtun0:-}" =~ ^10\.46\. ]]; then
  ip_addr_internet="$ip_uesimtun0"; dev_internet="uesimtun0"; table_internet="rt_uesimtun0"
fi

if [[ "${ip_uesimtun1:-}" =~ ^10\.45\. ]]; then
  ip_addr_ims="$ip_uesimtun1"; dev_ims="uesimtun1"; table_ims="rt_uesimtun1"
elif [[ "${ip_uesimtun1:-}" =~ ^10\.46\. ]]; then
  ip_addr_internet="$ip_uesimtun1"; dev_internet="uesimtun1"; table_internet="rt_uesimtun1"
fi

# --- POLICIES IMS -----------------------------------------------------------
if [[ -n "$ip_addr_ims" ]]; then
  # Pulisci e ricrea la tabella IMS: default via il device (N O N via IP)
  ip route flush table "$table_ims" 2>/dev/null || true
  ip route add default dev "$dev_ims" table "$table_ims"

  # Rule: Traffic originating from the IMS IP uses the IMS table.
  ip rule del from "$ip_addr_ims/32" table "$table_ims" 2>/dev/null || true
  ip rule add from "$ip_addr_ims/32" table "$table_ims" priority 10050

  # Rule: traffic TO Asterisk goes over IMS (so SIP goes into the core)
  ip rule del to "$ASTERISK_IP/32" table "$table_ims" 2>/dev/null || true
  ip rule add to "$ASTERISK_IP/32" table "$table_ims" priority 10040
fi

# --- (OPZIONALE) POLICIES INTERNET -----------------------------------------
if [[ -n "$ip_addr_internet" ]]; then
  ip route flush table "$table_internet" 2>/dev/null || true
  ip route add default dev "$dev_internet" table "$table_internet"

  ip rule del from "$ip_addr_internet/32" table "$table_internet" 2>/dev/null || true
  ip rule add from "$ip_addr_internet/32" table "$table_internet" priority 10100
fi

# Do not touch the default in the ‘main’ table and do not put ‘via $ip_addr_ims’
# Delete any residual /32 routes on 10.45/10.46 (if ever created in the past)
ip -4 route | awk '/^10\.45\.0\.[0-9]+\/32/ {print $1}' | xargs -r -n1 ip route del || true
ip -4 route | awk '/^10\.46\.0\.[0-9]+\/32/ {print $1}' | xargs -r -n1 ip route del || true

# Flush cache
ip route flush cache

