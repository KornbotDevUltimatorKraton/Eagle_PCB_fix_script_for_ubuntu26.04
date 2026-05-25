#!/bin/bash
# Script to automate the fix for Autodesk Eagle 9.6.2 on Linux (Ubuntu/Debian)
# This addresses:
# 1. Symbol lookup error: undefined symbol: xcb_dri3_get_supported_modifiers
# 2. "Eagle Is Not Responding" freezes inside the PCB editor

EAGLE_DIR="/home/kornbotdev/eagle-9.6.2"

echo "=== Starting Eagle PCB Fix ==="

# Check if Eagle directory exists
if [ ! -d "$EAGLE_DIR" ]; then
    echo "Error: Autodesk Eagle directory not found at $EAGLE_DIR"
    exit 1
fi

# Step 1: Backup and move conflicting libxcb-dri3 library
LIB_DIR="$EAGLE_DIR/lib"
BACKUP_DIR="$LIB_DIR/backup_xcb"

if [ -f "$LIB_DIR/libxcb-dri3.so.0" ]; then
    echo "Creating backup directory: $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"
    echo "Moving conflicting libxcb-dri3.so.0 to backup directory..."
    mv "$LIB_DIR/libxcb-dri3.so.0" "$BACKUP_DIR/"
else
    echo "libxcb-dri3.so.0 is already moved or doesn't exist in $LIB_DIR"
fi

# Step 2: Set up the wrapper script
BINARY="$EAGLE_DIR/eagle"
REAL_BINARY="$EAGLE_DIR/eagle.bin"

# If the original eagle binary hasn't been renamed to eagle.bin yet
if [ -f "$BINARY" ] && [ ! -L "$BINARY" ] && [ ! -f "$REAL_BINARY" ]; then
    echo "Renaming original binary to eagle.bin..."
    mv "$BINARY" "$REAL_BINARY"
fi

# Create the wrapper script
echo "Creating wrapper script at $BINARY..."
cat << 'EOF' > "$BINARY"
#!/bin/bash
# Autodesk Eagle wrapper script to prevent crashes and hangs on Linux
export LIBGL_ALWAYS_SOFTWARE=1
exec "$(dirname "$0")/eagle.bin" "$@"
EOF

# Make the wrapper executable
chmod +x "$BINARY"
echo "Wrapper script created and set as executable."

echo "=== Eagle PCB Fix Applied Successfully ==="
