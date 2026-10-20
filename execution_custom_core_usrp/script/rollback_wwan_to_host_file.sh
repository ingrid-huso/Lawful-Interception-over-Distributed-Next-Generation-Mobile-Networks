#!/bin/bash
set -euo pipefail

C1=nr_ue_1
C2=nr_ue_2

PID1=$(sudo docker inspect -f '{{.State.Pid}}' "$C1")
PID2=$(sudo docker inspect -f '{{.State.Pid}}' "$C2")

echo "[*] Restoring interfaces to host namespace..."

# Function to report interface to host netns (PID 1)
move_back() {
    local pid="$1"
    local ifname="$2"

    if sudo nsenter -t "$pid" -n ip link show "$ifname" &>/dev/null; then
        echo "    Moving $ifname back to host"
        sudo nsenter -t "$pid" -n ip link set "$ifname" netns 1
    fi
}

move_back "$PID1" wwan0
move_back "$PID1" wwan1
move_back "$PID2" wwan0
move_back "$PID2" wwan1

sleep 1

echo "[*] Re-applying original IP configuration on host..."

# Restore original config (the one you showed)
sudo ip link set wwan0 up 2>/dev/null || true
sudo ip addr add 10.46.0.2/30 dev wwan0 2>/dev/null || true
sudo ip route add 10.46.0.0/30 dev wwan0 src 10.46.0.2 2>/dev/null || true
sudo ip route add default via 10.46.0.1 dev wwan0 metric 21040 2>/dev/null || true

sudo ip link set wwan1 up 2>/dev/null || true
sudo ip addr add 10.46.0.3/29 dev wwan1 2>/dev/null || true
sudo ip route add 10.46.0.0/29 dev wwan1 src 10.46.0.3 2>/dev/null || true
sudo ip route add default via 10.46.0.4 dev wwan1 metric 21050 2>/dev/null || true

echo "[*] Current host routing:"
ip -4 route

echo "[*] Done."

