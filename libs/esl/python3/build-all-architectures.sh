#!/bin/bash

# Build ESL Python3 library for both x86_64 and ARM64 architectures

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🏗️  Building FreeSWITCH ESL Python3 for Multiple Architectures"
echo "============================================================"

# Build for x86_64 (your deployment target)
echo ""
echo "🖥️  Building for x86_64 (Intel/AMD servers)..."
"$SCRIPT_DIR/docker-build-multiarch.sh" linux/amd64

# Build for ARM64 (your development machine)
echo ""
echo "💻 Building for ARM64 (Apple Silicon/ARM servers)..."
"$SCRIPT_DIR/docker-build-multiarch.sh" linux/arm64

echo ""
echo "✅ Multi-architecture build complete!"
echo ""
echo "📁 Build outputs:"
echo "   x86_64: build_output_amd64/"
echo "   ARM64:  build_output_arm64/"
echo ""
echo "🚀 For deployment:"
echo "   Use build_output_amd64/ for your x86_64 Linux servers"
echo "   Use build_output_arm64/ for ARM64 Linux servers (or local testing)"

# Show file information if available
echo ""
echo "📊 Architecture verification:"
if command -v file >/dev/null 2>&1; then
    echo "x86_64 build:"
    file "$SCRIPT_DIR/build_output_amd64/_ESL.so" 2>/dev/null || echo "  Build not found"
    echo ""
    echo "ARM64 build:"
    file "$SCRIPT_DIR/build_output_arm64/_ESL.so" 2>/dev/null || echo "  Build not found"
fi