#!/usr/bin/env bash
set -euo pipefail

# ========================
# Config (override via env)
# ========================
PJ_VERSION="${PJ_VERSION:-2.15}"
PREFIX="${PREFIX:-/usr/local}"
PYTHON="${PYTHON:-python3}"
WORKDIR="${WORKDIR:-/usr/src}"

echo "[*] Using: PJ_VERSION=$PJ_VERSION, PREFIX=$PREFIX, PYTHON=$PYTHON, WORKDIR=$WORKDIR"

apt-get update
apt-get install -y \
  build-essential git pkg-config curl \
  libssl-dev libasound2-dev \
  python3-dev swig

# ========================
# Prepare workspace
# ========================
mkdir -p "$WORKDIR"
cd "$WORKDIR"

# ========================
# Fetch pjproject
# ========================
if [[ -d pjproject ]]; then
  echo "[*] pjproject exists. Updating and checking out $PJ_VERSION..."
  cd pjproject
  git fetch --all --tags
  git checkout "$PJ_VERSION"
else
  echo "[*] Cloning pjproject @$PJ_VERSION..."
  git clone --depth 1 --branch "$PJ_VERSION" https://github.com/pjsip/pjproject.git
  cd pjproject
fi

# ============ NUOVO: pulizia completa ============
make distclean || true

# ============ NUOVO: disabilita il video ovunque ============
mkdir -p pjlib/include/pj
cat > pjlib/include/pj/config_site.h <<'EOF'
#define PJMEDIA_HAS_VIDEO 0
#define PJSUA_HAS_VIDEO 0
EOF
# propaga anche ai binding Python
export CFLAGS="${CFLAGS:-} -fPIC -DPJMEDIA_HAS_VIDEO=0 -DPJSUA_HAS_VIDEO=0"

# (facoltativo, ma ok lasciarlo)
cat > user.mak <<'EOF'
APP_CFLAGS += -DPJMEDIA_HAS_VIDEO=0 -DPJSUA_HAS_VIDEO=0
EOF

# ========================
# Configure build
# ========================
echo "[*] Configuring (shared libs, TLS, SRTP, Python SWIG, NO VIDEO)..."
./configure \
  --prefix="$PREFIX" \
  --enable-shared \
  --with-ssl \
  --enable-srtp \
  --with-python \
  --disable-video

# ========================
# Build & install libs
# ========================
echo "[*] Building pjproject..."
make dep
make -j"$(nproc)"
echo "[*] Installing to $PREFIX ..."
make install

# ============ NEW: make libraries visible ============
ldconfig
export LD_LIBRARY_PATH="$PREFIX/lib:${LD_LIBRARY_PATH:-}"
grep -q 'LD_LIBRARY_PATH=.*\/usr\/local\/lib' "$HOME/.bashrc" 2>/dev/null || \
  echo 'export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH' >> "$HOME/.bashrc"

# ========================
# Build Python bindings
# ========================
echo "[*] Building Python pjsua2 bindings..."
cd pjsip-apps/src/swig/python
make clean || true
# CFLAGS includes NO-VIDEO macros
make -j"$(nproc)"
$PYTHON setup.py build

# Where to install the module
SITE=$($PYTHON - <<'PY'
import site, sys
sp = getattr(site, "getsitepackages", lambda: [])()
print(sp[0] if sp else site.getusersitepackages())
PY
)

# ============ NEW: remove any old copies ============
USR_SITE=$($PYTHON - <<'PY'
import site; print(site.getusersitepackages())
PY
)
echo "[*] Purging old pjsua2 from: $SITE and $USR_SITE"
rm -rf "$SITE"/pjsua2* "$USR_SITE"/pjsua2* 2>/dev/null || true

echo "[*] Installing Python module to: $SITE"
mkdir -p "$SITE"
cp -f build/lib.*/*_pjsua2*.so "$SITE"/
cp -f pjsua2.py "$SITE"/

# ========================
# Sanity check
# ========================
echo "[*] Verifying bindings..."
LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH \
PYTHONNOUSERSITE=1 \
$PYTHON - <<'PY'
import pjsua2 as pj
print("OK: pjsua2 imported; Endpoint ->", pj.Endpoint)
PY

cat <<'DONE'

============================================================
Done.

If "OK: pjsua2 imported" appears, puoi lanciare gli script:

  python3 /UERANSIM/build/receive_tls.py sample/your.wav
  python3 /UERANSIM/build/call_tls.py

NOTE:
- Se in passato avevi un pjsua2 in ~/.local, adesso è stato rimosso.
- Le librerie sono in /usr/local/lib (ldconfig già aggiornato).
============================================================
DONE

