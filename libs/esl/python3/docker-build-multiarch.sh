#!/bin/bash

# Multi-Architecture Docker Build Script for ESL Python3
# Supports building for different CPU architectures

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FREESWITCH_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

# Default architecture (can be overridden)
ARCH="${1:-linux/amd64}"

echo "=== FreeSWITCH ESL Python3 Multi-Arch Build ==="
echo "FreeSWITCH root: $FREESWITCH_ROOT"
echo "Script directory: $SCRIPT_DIR"
echo "Target architecture: $ARCH"

# Validate architecture
case $ARCH in
    "linux/amd64"|"linux/x86_64"|"x86_64"|"amd64")
        ARCH="linux/amd64"
        ARCH_SUFFIX="amd64"
        ;;
    "linux/arm64"|"linux/aarch64"|"arm64"|"aarch64")
        ARCH="linux/arm64"
        ARCH_SUFFIX="arm64"
        ;;
    *)
        echo "❌ Unsupported architecture: $ARCH"
        echo "Supported architectures:"
        echo "  - linux/amd64 (x86_64) - for Intel/AMD servers"
        echo "  - linux/arm64 (aarch64) - for ARM servers/Apple Silicon"
        echo ""
        echo "Usage: $0 [ARCHITECTURE]"
        echo "Example: $0 linux/amd64"
        exit 1
        ;;
esac

echo "Building for: $ARCH_SUFFIX"

# Create architecture-specific output directory
OUTPUT_DIR="$SCRIPT_DIR/build_output_${ARCH_SUFFIX}"
mkdir -p "$OUTPUT_DIR"

# Check if buildx is available for multi-arch builds
if ! docker buildx version >/dev/null 2>&1; then
    echo "❌ Docker buildx is required for multi-architecture builds"
    echo "Please enable Docker buildx or use Docker Desktop"
    exit 1
fi

# Create a buildx instance if needed
BUILDER_NAME="freeswitch-esl-builder"
if ! docker buildx inspect "$BUILDER_NAME" >/dev/null 2>&1; then
    echo "Creating Docker buildx instance..."
    docker buildx create --name "$BUILDER_NAME" --use
else
    docker buildx use "$BUILDER_NAME"
fi

# Build the Docker image for the target architecture
echo "Building Docker image for $ARCH..."
IMAGE_NAME="freeswitch-esl-python3:$ARCH_SUFFIX"

docker buildx build \
    --platform "$ARCH" \
    --tag "$IMAGE_NAME" \
    --load \
    -f "$SCRIPT_DIR/Dockerfile" \
    "$FREESWITCH_ROOT"

echo ""
echo "Running build in Docker container ($ARCH_SUFFIX)..."

# Run the build
docker run --rm \
    --platform "$ARCH" \
    -v "$OUTPUT_DIR:/output" \
    "$IMAGE_NAME" \
    bash -c "
        cd /workspace/libs/esl/python3
        ./build.sh
        
        echo ''
        echo 'Copying build artifacts to output directory...'
        cp _ESL.so ESL.py /output/
        echo 'Build artifacts copied to: /output'
        
        echo ''
        echo 'Architecture information:'
        uname -m
        file _ESL.so
        ldd _ESL.so || true
        
        echo ''
        echo 'Build completed successfully!'
        echo 'Output files:'
        ls -la /output/
    "

echo ""
echo "=== Build Complete ($ARCH_SUFFIX) ==="
echo "Built files are available in: $OUTPUT_DIR"
echo ""
echo "Architecture verification:"
if command -v file >/dev/null 2>&1; then
    file "$OUTPUT_DIR/_ESL.so" 2>/dev/null || echo "file command not available"
fi

echo ""
echo "To test the built library (on a $ARCH_SUFFIX Linux system):"
echo "  cd $OUTPUT_DIR"
echo "  python3 -c 'import ESL; print(\"ESL module imported successfully!\")'"
echo ""
echo "To install the library:"
echo "  sudo cp $OUTPUT_DIR/_ESL.so $OUTPUT_DIR/ESL.py \$(python3 -c 'import sysconfig; print(sysconfig.get_path(\"platlib\"))')"