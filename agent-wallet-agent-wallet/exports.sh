#!/bin/bash

# Agent Wallet exports.
#
# Static IP for this app's container on Umbrel's Docker network, plus optional
# wiring to a local Mempool explorer if one is installed. 10.21.21.60 is in the
# high end of the range to avoid colliding with the official apps (electrs
# 10.21.21.10, fulcrum 10.21.21.200, mempool 10.21.21.26-28).

export APP_AGENT_WALLET_IP="10.21.21.60"

# Mempool is OPTIONAL for Agent Wallet (it falls back to the public mempool.space
# API and the local indexer for fees). umbrelOS only injects the env of an app's
# *required* dependencies, so we detect an installed Mempool here (host-side) and
# point the wallet at it, the same pattern the official Mempool app uses to
# optionally wire to Lightning. We set two things:
#   *_MEMPOOL_API      - the backend API (internal docker IP, port 8999) used for
#                        fee estimates / chain data.
#   *_MEMPOOL_EXPLORER - the browser-facing web UI used for the dashboard's
#                        clickable explorer links. The internal API IP is NOT
#                        browser-reachable, so this is the LAN URL
#                        (http://<device>.local:3006); DEVICE_DOMAIN_NAME is
#                        provided by Umbrel before this file is sourced.
# When the official Mempool is not installed, neither var is set and the app uses
# the public mempool.space API + explorer.
#
# Mempool Pruned is deliberately NOT picked up here. It can run on the BLAKE2b
# Knots app, which also implements `bitcoin`, while this app's Lightning node is
# on the other chain, and fee and transaction lookups would then come from the
# wrong chain. Telling the two apart would mean querying a node from this file,
# where any failing command breaks the app and everything that depends on it.
installed="$("${UMBREL_ROOT}/scripts/app" ls-installed 2>/dev/null | tr ' ' '\n' || true)"
device="${DEVICE_DOMAIN_NAME:-umbrel.local}"
if echo "${installed}" | grep -qxF "mempool"; then
  export APP_AGENT_WALLET_MEMPOOL_API="http://10.21.21.27:8999"
  export APP_AGENT_WALLET_MEMPOOL_EXPLORER="http://${device}:3006"
fi
