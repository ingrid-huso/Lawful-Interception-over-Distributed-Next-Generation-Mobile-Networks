#!/bin/bash
set -euo pipefail
# ============================================================
# pcap2csv_full.sh — Full PCAP -> CSV conversion
# generates files renamed as *_2.csv
# ============================================================
FORCE=0
while getopts "f" opt; do
  case "$opt" in
    f) FORCE=1 ;;
  esac
done
TSHARK_BIN=$(command -v tshark)
if [ -z "$TSHARK_BIN" ]; then
    echo "tshark not found. Install with:"
    echo "sudo apt install tshark"
    exit 1
fi
# csv columns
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
# dataset directory
#directories=("10KB" "100KB" "1MB" "10MB")
directories=("10KB_noLI")
#directories=("10KB_noLI" "100KB_noLI" "1MB_noLI" "10MB_noLI")
BASE_DIR="../pcap_files"
#directories=("15sec" "30sec" "45sec" "60sec")
#directories=("15sec")
#directories=("15sec_noLI" "30sec_noLI" "45sec_noLI" "60sec_noLI")
#BASE_DIR="../pcap"
shopt -s nullglob
for dir in "${directories[@]}"; do
    parent_directory="$BASE_DIR/$dir"
    [ -d "$parent_directory" ] || continue
    for folder in "$parent_directory"/*; do
        [ -d "$folder" ] || continue
        echo "Working in: $folder"
        for file in "$folder"/*; do
            [ -f "$file" ] || continue
            ext="${file##*.}"
            if [[ "$ext" != "pcap" && "$ext" != "pcapng" ]]; then
                continue
            fi
            # new csv name
            csv="${file%.*}_2.csv"
            echo "Processing: $file"
            if [ -s "$csv" ] && [ "$FORCE" -ne 1 ]; then
                echo "   skip (already exists)"
                continue
            fi
            {
                echo '"No.","Time","Epoch","Source","Destination","Protocol","Length","Info"'
                "$TSHARK_BIN" -r "$file" "${FIELDS[@]}"
            } > "$csv"
            echo "   written: $csv"
        done
    done
done
