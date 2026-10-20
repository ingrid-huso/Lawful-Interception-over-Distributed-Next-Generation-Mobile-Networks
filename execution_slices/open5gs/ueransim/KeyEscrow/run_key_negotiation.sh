#!/bin/bash

echo "Inizio processo di Key Negotiation"

### 1.UE A generates rA
echo "[1] UE A generates rA..."
docker exec nr_ue_1 python3 /home/uea_phase1_gen_ra.py
docker cp nr_ue_1:/home/rA.txt .
### 1. UE A copies rA in AUSF
docker cp nr_ue_1:/home/rA.txt ausf:/home/rA.txt

### 2. UE B generates rB
echo "[2] UE B generates rB..."
docker exec nr_ue_2 python3 /home/ueb_phase1_gen_rb.py
docker cp nr_ue_2:/home/rB.txt .
### 2. UE B copies rB in AUSF
docker cp nr_ue_2:/home/rB.txt ausf:/home/rB.txt

### 3. AUSF receives rA and rB
echo "[3] AUSF receives rA and rB..."
docker exec ausf python3 /home/ausf_phase_receive_r.py
docker cp ausf:/home/id_rA.txt .
docker cp ausf:/home/id_rB.txt .
docker cp ausf:/home/rA.txt .
docker cp ausf:/home/rB.txt .

### 4. AUSF copy rA,idA and rB,idB in ueA, ueB and LEA
docker cp ausf:/home/id_rA.txt nr_ue_1:/home/id_rA.txt
docker cp ausf:/home/id_rB.txt nr_ue_1:/home/id_rB.txt
docker cp ausf:/home/rA.txt nr_ue_1:/home/rA.txt
docker cp ausf:/home/rB.txt nr_ue_1:/home/rB.txt

docker cp ausf:/home/id_rA.txt nr_ue_2:/home/id_rA.txt
docker cp ausf:/home/id_rB.txt nr_ue_2:/home/id_rB.txt
docker cp ausf:/home/rA.txt nr_ue_2:/home/rA.txt
docker cp ausf:/home/rB.txt nr_ue_2:/home/rB.txt

docker cp ausf:/home/id_rA.txt agency:/home/id_rA.txt
docker cp ausf:/home/id_rB.txt agency:/home/id_rB.txt
docker cp ausf:/home/rA.txt agency:/home/rA.txt
docker cp ausf:/home/rB.txt agency:/home/rB.txt

### 5. UE A and UE B calculate η
echo "[5] UE A and UE B calculate η..."
docker exec nr_ue_1 python3 /home/uea_phase2_receive_id.py
docker exec nr_ue_2 python3 /home/ueb_phase2_receive_id.py

### 6. AUSF calculates η and sends it to TKA
echo "[6] AUSF calculates η and sends it to TKA..."
docker exec ausf python3 /home/ausf_phase_calc_eta.py
docker cp ausf:/home/eta.txt .
docker cp eta.txt tka:/home/eta.txt

### 7. TKA signs η and sends η_signed to UE A, UE B, LEA
echo "[7] TKA signs η..."
docker exec tka python3 /home/tka_phase_sign_eta.py
docker cp tka:/home/eta_signed.bin .
docker cp eta_signed.bin nr_ue_1:/home/
docker cp eta_signed.bin nr_ue_2:/home/
docker cp eta_signed.bin agency:/home/

### 8. UE A, UE B and LEA generate K_AB
echo "[8] UE A, UE B and LEA generate K_AB..."
docker exec nr_ue_1 python3 /home/uea_phase3_gen_key.py
docker exec nr_ue_2 python3 /home/ueb_phase3_gen_key.py
docker exec agency python3 /home/lea_phase_gen_key.py

echo "Process complete! Shared keys have been generated."
