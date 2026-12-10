#!/usr/bin/env bash
set -Eeuo pipefail

# Build Apollo Router with the greedy incremental planner from
# https://github.com/rhino88/apollo-router/pull/3
if [[ -n "${APOLLO_ROUTER_BIN:-}" ]]; then
    cp "$APOLLO_ROUTER_BIN" ./router
    chmod +x ./router
    exit 0
fi

if ! command -v protoc >/dev/null 2>&1; then
    if [[ "$(uname -s)" == "Linux" ]] && command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y protobuf-compiler
    else
        echo "Error: protoc is required to build apollo-router from source." >&2
        exit 1
    fi
fi

REPO_URL="${APOLLO_ROUTER_REPO:-https://github.com/rhino88/apollo-router.git}"
REF="${APOLLO_ROUTER_REF:-feat/greedy-query-planner}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

git clone --depth 1 --branch "$REF" "$REPO_URL" "$TMP_DIR/apollo-router"
(
    cd "$TMP_DIR/apollo-router"
    unset RUSTUP_TOOLCHAIN
    cargo build --release -p apollo-router --bin router
)

cp "$TMP_DIR/apollo-router/target/release/router" ./router
chmod +x ./router
