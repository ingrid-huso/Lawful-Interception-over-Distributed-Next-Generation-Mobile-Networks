#!/bin/bash
set -euo pipefail
# Source directories
directories=("10KB" "100KB" "1MB" "10MB")
# Base directory (same location as the script)
base_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pcap_files"
for dir in "${directories[@]}"; do
  src="${base_dir}/${dir}"
  dst="${base_dir}/${dir}_2"
  # Create the destination folder if it doesn't exist
  mkdir -p "$dst"
  echo "📂 Copying CSV files from $src → $dst"
  # Find all .csv files inside $src and copy them preserving the structure
  find "$src" -type f -name "*.csv" | while read -r file; do
    # Compute the path relative to the source folder
    relpath="${file#$src/}"
    subdir="$(dirname "$relpath")"
    mkdir -p "$dst/$subdir"
    cp "$file" "$dst/$subdir/"
    echo "   Copied: $relpath"
  done
  echo "✅ Completed $dir"
  echo
done
echo "🏁 All CSV files have been copied to their respective *_2 folders."
