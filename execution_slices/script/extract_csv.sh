#!/bin/bash
set -euo pipefail

# Cartelle sorgenti
directories=("10KB" "100KB" "1MB" "10MB")
#directories=("15sec" "30sec" "45sec" "60sec")
#directories=("15sec_noLI" "30sec_noLI" "45sec_noLI" "60sec_noLI")
#directories=("10KB_noLI" "100KB_noLI" "1MB_noLI" "10MB_noLI")

# Directory base
base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pcap_files"
#base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pcap"

for dir in "${directories[@]}"; do

  src="${base_dir}/${dir}"
  dst_filtered="${base_dir}/${dir}_2"
  dst_full="${base_dir}/${dir}_3"

  mkdir -p "$dst_filtered"
  mkdir -p "$dst_full"

  echo "📂 Processando cartella: $src"

  # -------------------------
  # CSV filtrati (.csv ma NON _2.csv)
  # -------------------------
  find "$src" -type f -name "*.csv" ! -name "*_2.csv" | while read -r file; do

    relpath="${file#$src/}"
    subdir="$(dirname "$relpath")"

    mkdir -p "$dst_filtered/$subdir"

    mv "$file" "$dst_filtered/$subdir/"

    echo "   filtrato → $relpath"

  done

  # -------------------------
  # CSV full (_2.csv)
  # -------------------------
  find "$src" -type f -name "*_2.csv" | while read -r file; do

    relpath="${file#$src/}"
    subdir="$(dirname "$relpath")"

    mkdir -p "$dst_full/$subdir"

    mv "$file" "$dst_full/$subdir/"

    echo "   full → $relpath"

  done

  echo "✅ Completato $dir"
  echo

done

echo "🏁 CSV filtrati → *_2"
echo "🏁 CSV completi → *_3"
