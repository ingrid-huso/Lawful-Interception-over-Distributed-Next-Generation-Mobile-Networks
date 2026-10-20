#!/bin/bash
set -euo pipefail

# ============================================================
#   pcap2csv.sh — CSV extraction from PCAPs with robust fallbacks
#   Usage:
#     ./pcap2csv.sh             # generate CSVs only if missing/empty
#     ./pcap2csv.sh -f          # force regeneration/overwrite
#     OVERWRITE=1 ./pcap2csv.sh # alternative to -f
# ============================================================

# ===== Options =====
FORCE=0
while getopts "f" opt; do
  case "$opt" in
    f) FORCE=1 ;;
    *) ;;
  esac
done
shift $((OPTIND-1))
if [ "${OVERWRITE:-0}" = "1" ]; then
  FORCE=1
fi

# ===== Force a specific tshark binary (optional) =====
# export TSHARK_BIN="/usr/bin/tshark-4.2"
TSHARK_BIN="${TSHARK_BIN:-$(command -v tshark || true)}"
if [ -z "${TSHARK_BIN}" ] || [ ! -x "${TSHARK_BIN}" ]; then
  echo "ERROR: tshark not found. Install with: sudo apt update && sudo apt install -y tshark"
  exit 127
fi

# Build the tshark command compatible with your version
TS="${TSHARK_BIN}"
if "${TSHARK_BIN}" -o privs.warn_if_elevated:FALSE -v >/dev/null 2>&1; then
  TS="${TS} -o privs.warn_if_elevated:FALSE"
fi

# ===== Network parameters =====
UE_NETS=("10.45.0.0/24" "10.46.0.0/24")                    # UE networks (IMS/Internet)
CORE_NETS=("172.22.0.0/24" "172.19.0.0/24" "172.20.0.0/24") # core/infra networks to exclude
directories=("10KB" "100KB" "1MB" "10MB")

# ===== CSV columns =====
FIELDS=(-T fields -E separator=, -E quote=d \
  -e _ws.col.No. -e _ws.col.Time -e frame.time_epoch \
  -e _ws.col.Source -e _ws.col.Destination \
  -e _ws.col.Protocol -e _ws.col.Length -e _ws.col.Info)

# ===== Utility: build filter =====
build_ue_ip_filter() {
  local f="ip && ("
  local first=true
  for n in "${UE_NETS[@]}"; do
    if $first; then f+="ip.addr==$n"; first=false; else f+=" || ip.addr==$n"; fi
  done
  f+=")"
  for n in "${CORE_NETS[@]}"; do
    f+=" && !(ip.addr==$n)"
  done
  printf "%s" "$f"
}

build_ue_gtp_filter() {
  local f="gtp && ip && ("
  local first=true
  for n in "${UE_NETS[@]}"; do
    if $first; then f+="ip.addr==$n"; first=false; else f+=" || ip.addr==$n"; fi
  done
  f+=")"
  printf "%s" "$f"
}

UE_FILTER_IP="$(build_ue_ip_filter)"
UE_FILTER_GTP="$(build_ue_gtp_filter)"

# ===== Export to CSV with filter/display and optional decode =====
export_csv() {
  local in_pcap="$1"; shift
  local out_csv="$1"; shift
  local disp_filter="$1"; shift
  local decode_args="$1"; shift

  # First attempt: requested filter
  if [ -n "$disp_filter" ] && $TS -r "$in_pcap" $decode_args -Y "$disp_filter" -c 1 >/dev/null 2>&1; then
    $TS -r "$in_pcap" $decode_args -Y "$disp_filter" "${FIELDS[@]}" > "$out_csv" || true
  else
    : > "$out_csv"
  fi

  # Fallback #1: exclude ARP and broadcast
  if [ ! -s "$out_csv" ] && $TS -r "$in_pcap" -Y "not arp and not eth.dst[0] & 1" -c 1 >/dev/null 2>&1; then
    $TS -r "$in_pcap" -Y "not arp and not eth.dst[0] & 1" "${FIELDS[@]}" > "$out_csv" || true
  fi

  # Fallback #2: everything (better full than 0 bytes)
  if [ ! -s "$out_csv" ]; then
    $TS -r "$in_pcap" "${FIELDS[@]}" > "$out_csv" || true
  fi
}

# ===== Main loop =====
shopt -s nullglob
for dir in "${directories[@]}"; do
  parent_directory="../pcap_files/$dir"
  [ -d "$parent_directory" ] || continue

  for folder in "$parent_directory"/*; do
    [ -d "$folder" ] || continue
    echo "Working in the folder: $folder"

    for file in "$folder"/*; do
      [ -f "$file" ] || continue
      ext="${file##*.}"
      [[ "$ext" == "pcap" || "$ext" == "pcapng" ]] || continue

      base="$(basename "$file")"
      csv="${file%.*}.csv"
      echo "  Processing file: $file"

      # Skip if it already exists and is non-empty, unless regeneration is forced
      if [ -s "$csv" ] && [ "$FORCE" -ne 1 ]; then
        echo "    (skip) already exists: $csv"
        continue
      fi

      case "$base" in
        # Decapsulated PCAPs or from UE tunnel interfaces (UE_tun*, POI_dec*)
        UE*_tun*.pcap|UE*_tun*.pcapng|POI_dec*.pcap|POI_dec*.pcapng)
          export_csv "$file" "$csv" "$UE_FILTER_IP" ""
          ;;
        # PCAPs with GTP-U on the core side (UPF*, POI*)
        UPF*.pcap|UPF*.pcapng|POI*.pcap|POI*.pcapng)
          export_csv "$file" "$csv" "$UE_FILTER_GTP" "-d udp.port==2152,gtp"
          ;;
        # MDF: no filter (as in your original script)
        MDF*.pcap|MDF*.pcapng)
          export_csv "$file" "$csv" "" ""
          ;;
        # Default: try "plain" IP; fallback will cover the rest
        *)
          export_csv "$file" "$csv" "$UE_FILTER_IP" ""
          ;;
      esac

      if [ -s "$csv" ]; then
        if [ "$FORCE" -eq 1 ]; then
          echo "    (ok) rewritten: $csv"
        else
          echo "    (ok) written: $csv"
        fi
      else
        echo "    (warn) CSV still empty after fallback: the pcap may contain only ARP/broadcast or be empty."
      fi
    done
  done
done
