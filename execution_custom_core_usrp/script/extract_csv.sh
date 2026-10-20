#!/bin/bash
set -euo pipefail
# Source directories
#directories=("10Kb" "100kb" "1MB" "10MB")
#directories=("15sec" "30sec" "45sec" "60sec")
#directories=("15sec_noLI" "30sec_noLI" "45sec_noLI" "60sec_noLI")
directories=("10Kb_noLI" "100Kb_noLI" "1MB_noLI" "10MB_noLI")
# Base directory
base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pcap_files"
#base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pcap"
for dir in "${directories[@]}"; do
  src="${base_dir}/${dir}"
  dst_filtered="${base_dir}/${dir}_2"
  dst_full="${base_dir}/${dir}_3"
  mkdir -p "$dst_filtered"
  mkdir -p "$dst_full"
  echo "📂 Processing folder: $src"
  # -------------------------
  # Filtered CSVs (.csv but NOT _2.csv)
  # -------------------------
  find "$src" -type f -name "*.csv" ! -name "*_2.csv" | while read -r file; do
    relpath="${file#$src/}"
    subdir="$(dirname "$relpath")"
    mkdir -p "$dst_filtered/$subdir"
    mv "$file" "$dst_filtered/$subdir/"
    echo "   filtered → $relpath"
  done
  # -------------------------
  # Full CSVs (_2.csv)
  # -------------------------
  find "$src" -type f -name "*_2.csv" | while read -r file; do
    relpath="${file#$src/}"
    subdir="$(dirname "$relpath")"
    mkdir -p "$dst_full/$subdir"
    mv "$file" "$dst_full/$subdir/"
    echo "   full → $relpath"
  done
  echo "✅ Completed $dir"
  echo
done
echo "🏁 Filtered CSVs → *_2"
echo "🏁 Full CSVs → *_3"
