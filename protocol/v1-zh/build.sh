#!/bin/bash
# Concatenates structure + L1-L5 into protocol.md for single-file consumption.
# Usage: ./build.sh
# Output: protocol.md (overwritten)

set -e

DIR="$(cd "$(dirname "$0")" && pwd)"

build_file() {
  local output="$1"
  shift
  local files=("$@")

  > "$output"
  local first=1
  for file in "${files[@]}"; do
    local path="$DIR/$file"
    if [ ! -f "$path" ]; then
      continue
    fi
    if [ "$first" -eq 0 ]; then
      echo "" >> "$output"
      echo "---" >> "$output"
      echo "" >> "$output"
    fi
    cat "$path" >> "$output"
    first=0
  done
}

build_file "$DIR/protocol.md" \
  "structure.md" \
  "layer-1.md" \
  "layer-2.md" \
  "layer-3.md" \
  "layer-4.md" \
  "layer-5.md"

echo "Built:"
wc -l "$DIR/protocol.md"
