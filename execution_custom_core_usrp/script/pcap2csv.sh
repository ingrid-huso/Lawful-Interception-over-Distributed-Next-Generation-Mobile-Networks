#!/bin/bash
set -euo pipefail

# ============================================================
#   pcap2csv.sh — CSV extraction from PCAPs adapted to your scenario
#
#   Usage:
#     ./pcap2csv.sh
#     ./pcap2csv.sh -f
#     OVERWRITE=1 ./pcap2csv.sh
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

# ===== tshark =====
TSHARK_BIN="${TSHARK_BIN:-$(command -v tshark || true)}"
if [ -z "${TSHARK_BIN}" ] || [ ! -x "${TSHARK_BIN}" ]; then
  echo "ERROR: tshark not found. Install with:"
  echo "sudo apt update && sudo apt install -y tshark"
  exit 127
fi

TS_CMD=("${TSHARK_BIN}")
if "${TSHARK_BIN}" -o privs.warn_if_elevated:FALSE -v >/dev/null 2>&1; then
  TS_CMD+=("-o" "privs.warn_if_elevated:FALSE")
fi

# ===== Networks for your scenario =====
UE_NETS=("10.45.0.0/24")
CORE_NETS=("172.22.0.0/24" "172.20.0.0/24")

# ===== Folders =====
# Edit here if your datasets have different names
#directories=("10Kb" "100kb" "1MB" "10MB")
#directories=("100kb")
directories=("10Kb_noLI" "100Kb_noLI" "1MB_noLI" "10MB_noLI")

#directories=("15sec" "30sec" "45sec" "60sec")
#directories=("15sec_noLI" "30sec_noLI" "45sec_noLI" "60sec_noLI")
#directories=("45sec")

# Base directory for pcaps
BASE_DIR="../pcap_files"
#BASE_DIR="../pcap"

# ===== CSV columns =====
FIELDS=(
  -T fields
  -E separator=,
  -E quote=d
  -e _ws.col.No.
  -e _ws.col.Time
  -e frame.time_epoch
  -e _ws.col.Source
  -e _ws.col.Destination
  -e _ws.col.Protocol
  -e _ws.col.Length
  -e _ws.col.Info
)

# ===== Build filters =====
build_ue_ip_filter() {
  local f="ip && ("
  local first=true
  for n in "${UE_NETS[@]}"; do
    if $first; then
      f+="ip.addr==$n"
      first=false
    else
      f+=" || ip.addr==$n"
    fi
  done
  f+=")"
  printf "%s" "$f"
}

build_ue_gtp_filter() {
  local f="ip && ("
  local first=true
  for n in "${UE_NETS[@]}"; do
    if $first; then
      f+="ip.addr==$n"
      first=false
    else
      f+=" || ip.addr==$n"
    fi
  done
  f+=")"
  printf "%s" "$f"
}

UE_FILTER_IP="$(build_ue_ip_filter)"
UE_FILTER_GTP="$(build_ue_gtp_filter)"

# ===== CSV export function =====
export_csv() {
  local in_pcap="$1"; shift
  local out_csv="$1"; shift
  local disp_filter="$1"; shift
  local decode_mode="$1"; shift

  local -a extra_args=()

  if [ "$decode_mode" = "gtp" ]; then
    extra_args=(-d udp.port==2152,gtp)
  fi

  # Attempt 1: requested filter
  if [ -n "$disp_filter" ]; then
    if "${TS_CMD[@]}" -r "$in_pcap" "${extra_args[@]}" -Y "$disp_filter" -c 1 >/dev/null 2>&1; then
      "${TS_CMD[@]}" -r "$in_pcap" "${extra_args[@]}" -Y "$disp_filter" "${FIELDS[@]}" > "$out_csv" || true
    else
      : > "$out_csv"
    fi
  else
    "${TS_CMD[@]}" -r "$in_pcap" "${extra_args[@]}" "${FIELDS[@]}" > "$out_csv" || true
  fi

  # Fallback 1: no ARP and no broadcast
  if [ ! -s "$out_csv" ]; then
    if "${TS_CMD[@]}" -r "$in_pcap" "${extra_args[@]}" -Y "not arp and not eth.dst[0] & 1" -c 1 >/dev/null 2>&1; then
      "${TS_CMD[@]}" -r "$in_pcap" "${extra_args[@]}" -Y "not arp and not eth.dst[0] & 1" "${FIELDS[@]}" > "$out_csv" || true
    fi
  fi

  # Fallback 2: everything
  if [ ! -s "$out_csv" ]; then
    "${TS_CMD[@]}" -r "$in_pcap" "${extra_args[@]}" "${FIELDS[@]}" > "$out_csv" || true
  fi
}

# ===== Main =====
shopt -s nullglob

for dir in "${directories[@]}"; do
  parent_directory="$BASE_DIR/$dir"
  [ -d "$parent_directory" ] || {
    echo "[WARN] Folder not found: $parent_directory"
    continue
  }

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

      if [ -s "$csv" ] && [ "$FORCE" -ne 1 ]; then
        echo "    (skip) already exists: $csv"
        continue
      fi

      case "$base" in
        # UE tunnel: UE IP traffic
        UE1_tun*.pcap|UE1_tun*.pcapng|UE2_tun*.pcap|UE2_tun*.pcapng)
          export_csv "$file" "$csv" "$UE_FILTER_IP" ""
          ;;

        # CC_agency: UE <-> core traffic visible as normal IP
        CC_agency*.pcap|CC_agency*.pcapng|CC*.pcap|CC*.pcapng)
          export_csv "$file" "$csv" "$UE_FILTER_IP" ""
          ;;

        # POI: your screenshots show SIP/SDP/SRTP/TCP already visible on the UE/core side
        POI*.pcap|POI*.pcapng)
          export_csv "$file" "$csv" "$UE_FILTER_IP" ""
          ;;

        # UPF: GTP-U is present here, so explicit decode
        UPF*.pcap|UPF*.pcapng)
          export_csv "$file" "$csv" "$UE_FILTER_GTP" "gtp"
          ;;

        # MDF: no filter
        MDF*.pcap|MDF*.pcapng)
          export_csv "$file" "$csv" "" ""
          ;;

        # Default: try with UE IP traffic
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
        echo "    (warn) CSV still empty after fallback: check the pcap."
      fi
    done
  done
done
