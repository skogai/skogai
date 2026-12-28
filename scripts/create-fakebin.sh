#!/bin/bash

# Source directory with .sh scripts
SOURCE_DIR="${1:-$HOME/.local/src/argc-completions/completions}"
# Target directory for binaries without .sh extension
TARGET_DIR="${2:-/tmp/fakebin}"

# Create target directory if it doesn't exist
mkdir -p "$TARGET_DIR"

# Process all .sh files
for script in "$SOURCE_DIR"/*.sh; do
  [ -f "$script" ] || continue

  # Get basename without .sh
  basename=$(basename "$script" .sh)

  # Create symlink without .sh extension
  ln -sf "$(realpath "$script")" "$TARGET_DIR/$basename"
  chmod +x "$TARGET_DIR/$basename"

  echo "Created: $TARGET_DIR/$basename -> $script"
done

echo ""
echo "Add to your PATH:"
echo "export PATH=\"$TARGET_DIR:\$PATH\""
