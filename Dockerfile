FROM rust:1.100 AS builder

WORKDIR /app
# Build dependencies against a stub main first, so this layer is cached
# until Cargo.toml / Cargo.lock change.
COPY Cargo.toml Cargo.lock ./
COPY model ./model
RUN mkdir src && echo 'fn main() {}' > src/main.rs \
    && cargo build --release \
    && rm -rf src target/release/BatteryStatServer target/release/deps/BatteryStatServer-*
COPY src ./src

# COPY keeps the checkout's mtimes. When the stub above was built after the
# checkout, cargo takes src/main.rs for unchanged and ships the empty stub, so
# touch it; the grep fails the build if the stub gets through anyway.
RUN touch src/main.rs \
    && cargo build --release \
    && grep -q '/api/battery/health' target/release/BatteryStatServer
FROM debian:bookworm-slim

RUN apt-get update && apt-get upgrade -y --no-install-recommends && apt-get install -y ca-certificates curl && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/BatteryStatServer /usr/local/bin/BatteryStatServer

USER 10001

# /ping answers only when the ClickHouse round trip behind it succeeds.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -fsS "http://localhost:${PORT:-8080}/ping" || exit 1

ENTRYPOINT ["BatteryStatServer"]
