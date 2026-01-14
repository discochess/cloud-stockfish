#!/usr/bin/env bash
set -euo pipefail

# Build cloud-optimized Stockfish for local architecture
IMAGE_NAME="${IMAGE_NAME:-stockfish-optimized}"
SF_VERSION="${SF_VERSION:-sf_17.1}"

echo "Building Stockfish ${SF_VERSION} optimized for $(uname -m)..."

docker build \
    --build-arg SF_VERSION="${SF_VERSION}" \
    -t "${IMAGE_NAME}:${SF_VERSION}" \
    -t "${IMAGE_NAME}:latest" \
    .

echo ""
echo "Build complete: ${IMAGE_NAME}:latest"
echo ""
echo "Test with:"
echo "  docker run --rm ${IMAGE_NAME} <<< 'bench'"
echo ""
echo "============================================"
echo "Multi-architecture builds (requires buildx):"
echo "============================================"
echo ""
echo "# AMD64 only (Intel/AMD servers):"
echo "docker buildx build --platform linux/amd64 -t ${IMAGE_NAME}:amd64 ."
echo ""
echo "# ARM64 only (Graviton, Apple Silicon):"
echo "docker buildx build --platform linux/arm64 -t ${IMAGE_NAME}:arm64 ."
echo ""
echo "# Both architectures:"
echo "docker buildx build --platform linux/amd64,linux/arm64 -t ${IMAGE_NAME}:multi ."
