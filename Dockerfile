# Cloud-Optimized Stockfish Build
# Builds Stockfish with architecture-specific CPU optimizations
#
# Key optimizations:
# - AMD64: x86-64-bmi2 (BMI2 instructions for faster bitboards)
# - ARM64: armv8 (NEON SIMD, native on Graviton/Apple Silicon)

FROM debian:12-slim AS builder

ARG TARGETARCH
ARG SF_VERSION=sf_17.1

# Install build dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
        make \
        g++ \
        wget \
    && rm -rf /var/lib/apt/lists/*

# Clone Stockfish at specific version
RUN git clone --depth 1 --branch ${SF_VERSION} \
    https://github.com/official-stockfish/Stockfish.git /stockfish

WORKDIR /stockfish/src

# Build with architecture-specific optimizations:
#
# AMD64 (x86-64-bmi2):
#   - Targets Intel Haswell (2013) and newer
#   - Enables PEXT/PDEP instructions for faster bitboard operations
#   - Requires BMI2 support (all major cloud providers since ~2015)
#
# ARM64 (armv8):
#   - Native support for AWS Graviton, Apple Silicon
#   - Enables NEON SIMD instructions
#   - Optimal for ARM-based cloud instances
#
RUN if [ "$TARGETARCH" = "amd64" ]; then \
        echo "Building for AMD64 with BMI2 optimizations..."; \
        make -j$(nproc) build ARCH=x86-64-bmi2; \
    elif [ "$TARGETARCH" = "arm64" ]; then \
        echo "Building for ARM64 with ARMv8 optimizations..."; \
        make -j$(nproc) build ARCH=armv8; \
    else \
        echo "Unknown architecture: $TARGETARCH"; \
        exit 1; \
    fi

# Minimal runtime image
FROM debian:12-slim

# Copy optimized binary
COPY --from=builder /stockfish/src/stockfish /usr/games/stockfish

# Install only runtime dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Verify binary works
RUN echo "quit" | /usr/games/stockfish

# Set up entrypoint
ENV PATH="/usr/games:${PATH}"
ENTRYPOINT ["/usr/games/stockfish"]

# Metadata
LABEL org.opencontainers.image.source="https://github.com/OWNER/cloud-stockfish"
LABEL org.opencontainers.image.description="Cloud-optimized Stockfish chess engine"
LABEL org.opencontainers.image.licenses="MIT"
