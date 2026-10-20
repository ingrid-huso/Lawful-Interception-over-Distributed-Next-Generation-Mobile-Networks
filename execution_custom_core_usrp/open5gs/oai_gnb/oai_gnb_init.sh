#!/usr/bin/env bash
# OAI gNB autostart – output visibile da host con docker logs
# 26/01/2026

set -euo pipefail

echo "[INIT] ===== OAI gNB startup ====="
echo "[INIT] COMPONENT_NAME=${COMPONENT_NAME:-unset}"
echo "[INIT] CONF_DIR=${CONF_DIR:-unset}"

CONF_DIR="${CONF_DIR:-/home/oai/gnb_config}"

case "${COMPONENT_NAME:-}" in
  oai-gnb-1)
    CONF_FILE="oai-gnb-1_prova77.conf"
    ;;
  oai-gnb-2)
    CONF_FILE="oai-gnb-2_78.conf"
    ;;
  *)
    echo "[ERROR] COMPONENT_NAME non valido"
    exit 1
    ;;
esac

CONF_PATH="${CONF_DIR}/${CONF_FILE}"

if [[ ! -f "$CONF_PATH" ]]; then
  echo "[ERROR] File conf non trovato: $CONF_PATH"
  ls -lah "$CONF_DIR" || true
  exit 1
fi

echo "[INIT] Usando config: $CONF_PATH"
echo "[INIT] Avvio nr-softmodem (log in stdout)"

# exec = il processo diventa PID 1 del container
# tutto ciò che stampa → docker logs
exec /opt/openairinterface5g/cmake_targets/ran_build/build/nr-softmodem \
  --gNB \
  -O "$CONF_PATH" \
  -E \
  --usrp-tx-thread-config 1 \
  --gNBs.[0].min_rxtxtime 6

