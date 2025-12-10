#!/bin/bash

# Docker Build and Run Script for ESL Python3
# This script builds the Docker image and runs the build process

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FREESWITCH_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

echo "=== FreeSWITCH ESL Python3 Docker Build ==="
echo "FreeSWITCH root: $FREESWITCH_ROOT"
echo "Script directory: $SCRIPT_DIR"

# Build the Docker image
echo "Building Docker image..."
docker build -t freeswitch-esl-python3 -f "$SCRIPT_DIR/Dockerfile" "$FREESWITCH_ROOT"

# Create output directory
OUTPUT_DIR="$SCRIPT_DIR/build_output"
mkdir -p "$OUTPUT_DIR"

echo ""
echo "Running build in Docker container..."

# Run the build
docker run --rm \
    -v "$OUTPUT_DIR:/output" \
    freeswitch-esl-python3 \
    bash -c "
        cd /workspace/libs/esl/python3
        ./build.sh
        
        echo ''
        echo 'Copying build artifacts to output directory...'
        cp _ESL.so ESL.py /output/
        echo 'Build artifacts copied to: /output'
        
        echo ''
        echo 'Build completed successfully!'
        echo 'Output files:'
        ls -la /output/
    "

echo ""
echo "=== Build Complete ==="
echo "Built files are available in: $OUTPUT_DIR"
echo ""
echo "To test the built library:"
echo "  cd $OUTPUT_DIR"
echo "  python3 -c 'import ESL; print(\"ESL module imported successfully!\")'"
echo ""
echo "To install the library system-wide:"
echo "  sudo cp $OUTPUT_DIR/_ESL.so $OUTPUT_DIR/ESL.py \$(python3 -c 'import sysconfig; print(sysconfig.get_path(\"platlib\"))')"