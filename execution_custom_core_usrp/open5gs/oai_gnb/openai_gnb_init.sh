#!/bin/bash
set -euo pipefail

echo "=== Starting OpenAirInterface gNB (parametri da template; IP da .env) ==="

# Carica opzionalmente un .env (puoi cambiare il path con ENV_FILE=/percorso/.env)
ENV_FILE_DEFAULT="../.env"
ENV_FILE="${ENV_FILE:-$ENV_FILE_DEFAULT}"
if [[ -f "$ENV_FILE" ]]; then
  echo "Loading env from $ENV_FILE"
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

# Controlli minimi: prendiamo SOLO IP da .env
: "${HOST_IP:?HOST_IP mancante nel .env}"
: "${AMF_IP:?AMF_IP mancante nel .env}"
# UPF_IP è opzionale per gNB (non sempre usato nella conf gNB); se presente lo useremo
UPF_IP="${UPF_IP:-}"

# Selettore gNB1/gNB2 (richiede COMPONENT_NAME impostato dal container)
: "${COMPONENT_NAME:?COMPONENT_NAME mancante (usa oai-gnb-1 o oai-gnb-2)}"
case "$COMPONENT_NAME" in
  oai-gnb-1)
    : "${NR_GNB_IP_1_x310:?NR_GNB_IP_1_x310 mancante nel .env}"
    X310_IP="$NR_GNB_IP_1_x310"
    ;;
  oai-gnb-2)
    : "${NR_GNB_IP_2_x310:?NR_GNB_IP_2_x310 mancante nel .env}"
    X310_IP="$NR_GNB_IP_2_x310"
    ;;
  *)
    echo "Unknown COMPONENT_NAME='$COMPONENT_NAME' (usa: oai-gnb-1 | oai-gnb-2)"
    exit 1
    ;;
esac

CONF_DIR=${CONF_DIR:-/home/oai/gnb_config}
mkdir -p "$CONF_DIR"
sudo chown -R oai:oai "$CONF_DIR" 2>/dev/null || true
sudo chmod -R a+rwx "$CONF_DIR" 2>/dev/null || true
CONFIG_FILE="$CONF_DIR/${COMPONENT_NAME}.conf"

# Scegli il template: NON lo modifichiamo nei parametri radio, li lasciamo com'è nel file
TEMPLATE="${TEMPLATE_PATH:-/opt/openairinterface5g/targets/PROJECTS/GENERIC-NR-5GC/CONF/demo_restart_gnb_3996_20MHz.conf}"
if [[ ! -f "$TEMPLATE" ]]; then
  TEMPLATE="/opt/openairinterface5g/targets/PROJECTS/GENERIC-NR-5GC/CONF/gnb.sa.band78.fr1.106PRB.usrpb210.conf"
fi

echo "→ Template: $TEMPLATE"
echo "→ Scriveremo: $CONFIG_FILE"
echo "Bind (NGAP/GTP-U): ${HOST_IP} | AMF: ${AMF_IP} | UPF: ${UPF_IP:-<non usato>} | X310: ${X310_IP}"

# Copia secca del template
cp -f "$TEMPLATE" "$CONFIG_FILE"

# Helper sed safe-inplace
sed_i() { sed -i -E "$@" "$CONFIG_FILE"; }

# --- NETWORK_INTERFACES: aggiorna SOLO gli IP (lascia invariato tutto il resto dal template)
# Se le chiavi non sono presenti, aggiunge/crea un blocco standard a fondo file.
if grep -q "NETWORK_INTERFACES" "$CONFIG_FILE"; then
  sed_i "s@(GNB_IPV4_ADDRESS_FOR_NG_AMF[[:space:]]*=[[:space:]]*\")[0-9./]+(\")@\\1${HOST_IP}/24\\2@"
  sed_i "s@(GNB_IPV4_ADDRESS_FOR_NGU[[:space:]]*=[[:space:]]*\")[0-9./]+(\")@\\1${HOST_IP}/24\\2@"
  sed_i "s@(GNB_PORT_FOR_S1U[[:space:]]*=[[:space:]]*)[0-9]+;@\\12152;@"
else
  cat >> "$CONFIG_FILE" <<EOF

NETWORK_INTERFACES :
{
  GNB_IPV4_ADDRESS_FOR_NG_AMF = "${HOST_IP}/24";
  GNB_IPV4_ADDRESS_FOR_NGU    = "${HOST_IP}/24";
  GNB_PORT_FOR_S1U            = 2152;
};
EOF
fi

# --- AMF_IP (obbligatorio)
if grep -q "amf_ip_address" "$CONFIG_FILE"; then
  sed_i "s@(amf_ip_address[^\{]*\{[[:space:]]*ipv4[[:space:]]*=[[:space:]]*\")[0-9.]+(\")@\\1${AMF_IP}\\2@"
else
  # se manca, aggiungi una sezione AMF nel blocco gNB
  sed_i "0,/gNBs[[:space:]]*=/s//gNBs = (\n {\n    amf_ip_address = ({ ipv4 = \"${AMF_IP}\"; });/"
fi

# --- UPF_IP (opzionale; molti template gNB non lo usano)
if [[ -n "$UPF_IP" ]]; then
  if grep -q "upf_ip_address" "$CONFIG_FILE"; then
    sed_i "s@(upf_ip_address[^\{]*\{[[:space:]]*ipv4[[:space:]]*=[[:space:]]*\")[0-9.]+(\")@\\1${UPF_IP}\\2@"
  else
    # non forzare se non previsto dal template; lo aggiungiamo in coda con commento
    cat >> "$CONFIG_FILE" <<EOF

# Nota: il template originale non aveva upf_ip_address; lo aggiungiamo qui
upf_ip_address = ({ ipv4 = "${UPF_IP}"; });
EOF
  fi
fi

# --- RUs: sostituisci SOLO il blocco RUs per puntare alla X310 corretta.
# Lasciamo invariati tutti gli altri parametri radio dal template.
tmp_ru="/tmp/ru_block.$$"
cat > "$tmp_ru" <<EOF
RUs = (
{
  local_rf = "yes";
  nb_tx = 1;
  nb_rx = 1;
  # mantieni attenuazioni/gain tipiche; NON tocchiamo il resto del template
  att_tx = 0;
  att_rx = 12;
  device = "usrp";
  sdr_addrs = "addr=${X310_IP}";
  eNB_instances = [0];
}
);
EOF

# Elimina un eventuale blocco RUs esistente e appende il nuovo
sed -i -E '/^[[:space:]]*RUs[[:space:]]*=/,/^\)[[:space:]]*;[[:space:]]*$/d' "$CONFIG_FILE" || true
printf '\n' >> "$CONFIG_FILE"
cat "$tmp_ru" >> "$CONFIG_FILE"
rm -f "$tmp_ru"

echo "===== Verifica rapida campi aggiornati ====="
grep -En 'NETWORK_INTERFACES|GNB_IPV4|amf_ip|upf_ip|RUs|sdr_addrs' "$CONFIG_FILE" || true
echo "============================================"

if [[ "${DRY_RUN:-0}" == "1" ]]; then
  echo "DRY_RUN=1 → stop here."
  exit 0
fi

echo "=== Launching nr-softmodem ==="

# Keep the container running indefinitely
tail -f /dev/null

: << 'COMMENT'
exec sudo /opt/openairinterface5g/cmake_targets/ran_build/build/nr-softmodem \
  --gNB \
  -O "$CONFIG_FILE" \
  -E \
  --usrp-tx-thread-config 1 \
  --log_config.global_log_options level,nocolor,time
COMMENT

