#!/bin/bash

echo "Starting Key Negotiation process"

mkdir -p ./tmp_copy

### 1. UE A generates rA
echo "[1] UE A generates rA..."
docker exec nr_ue_1 python3 /UERANSIM/build/KeyEscrow/uea_phase1_gen_ra.py
docker cp nr_ue_1:/home/rA.txt ./tmp_copy/rA.txt
#docker cp ./tmp_copy/rA.txt nr_ue_1:/UERANSIM/build/

### 1. UE A copies rA to AUSF
docker cp ./tmp_copy/rA.txt ausf:/home/rA.txt

### 2. UE B generates rB
echo "[2] UE B generates rB..."
docker exec nr_ue_2 python3 /UERANSIM/build/KeyEscrow/ueb_phase1_gen_rb.py
docker cp nr_ue_2:/home/rB.txt ./tmp_copy/rB.txt
#docker cp ./tmp_copy/rB.txt nr_ue_2:/UERANSIM/build/

### 2. UE B copies rB to AUSF
docker cp ./tmp_copy/rB.txt ausf:/home/rB.txt

### 3. AUSF receives rA and rB
echo "[3] AUSF receives rA and rB..."
docker exec ausf python3 /mnt/ausf/KeyEscrow/ausf_phase_receive_r.py
docker cp ausf:/home/id_rA.txt ./tmp_copy/id_rA.txt
docker cp ausf:/home/id_rB.txt ./tmp_copy/id_rB.txt
docker cp ausf:/home/rA.txt ./tmp_copy/rA.txt
docker cp ausf:/home/rB.txt ./tmp_copy/rB.txt

### 4. AUSF copies rA, idA and rB, idB to UE A, UE B and LEA
for target in nr_ue_1 nr_ue_2 agency; do
    docker cp ./tmp_copy/id_rA.txt $target:/home/id_rA.txt
    docker cp ./tmp_copy/id_rB.txt $target:/home/id_rB.txt
    docker cp ./tmp_copy/rA.txt $target:/home/rA.txt
    docker cp ./tmp_copy/rB.txt $target:/home/rB.txt
done

### 5. UE A and UE B compute η
echo "[5] UE A and UE B compute η..."
docker exec nr_ue_1 python3 /UERANSIM/build/KeyEscrow/uea_phase2_receive_id.py
docker exec nr_ue_2 python3 /UERANSIM/build/KeyEscrow/ueb_phase2_receive_id.py

### 6. AUSF computes η and sends it to TKA
echo "[6] AUSF computes η and sends it to TKA..."
docker exec ausf python3 /mnt/ausf/KeyEscrow/ausf_phase_calc_eta.py
docker cp ausf:/home/eta.txt ./tmp_copy/eta.txt
docker cp ./tmp_copy/eta.txt tka:/home/eta.txt

### 7. TKA signs η and sends η_signed to UE A, UE B and LEA
echo "[7] TKA signs η..."
docker exec tka python3 /mnt/tka/KeyEscrow/tka_phase_sign_eta.py
docker cp tka:/home/eta_signed.bin ./tmp_copy/eta_signed.bin
for target in nr_ue_1 nr_ue_2 agency; do
    docker cp ./tmp_copy/eta_signed.bin $target:/home/eta_signed.bin
done

### 8. UE A, UE B and LEA generate K_AB
echo "[8] UE A, UE B and LEA generate K_AB..."
docker exec nr_ue_1 python3 /UERANSIM/build/KeyEscrow/uea_phase3_gen_key.py
docker exec nr_ue_2 python3 /UERANSIM/build/KeyEscrow/ueb_phase3_gen_key.py
docker exec nr_ue_1 cp /home/keyA.txt /UERANSIM/build/
docker exec nr_ue_1 cp /home/keyA_files.txt /UERANSIM/build/
docker exec nr_ue_2 cp /home/keyB.txt /UERANSIM/build/
docker exec nr_ue_2 cp /home/keyB_files.txt /UERANSIM/build/

docker exec agency python3 /home/openli-testagency/KeyEscrow/lea_phase_gen_key.py
docker exec agency cp /home/keyLEA.txt /home/openli-testagency/
docker exec agency cp /home/keyLEA_files.txt /home/openli-testagency/
echo "Process completed! The shared keys have been successfully generated."
