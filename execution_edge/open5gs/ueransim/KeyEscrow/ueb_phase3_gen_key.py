with open("/home/id_rB.txt") as f:
    rA, idA = map(int, f.read().split(","))
with open("/home/id_rA.txt") as f:
    rB, idB = map(int, f.read().split(","))
# Calculate the shared key K_AB by UE B
from nodo_b import nodoB_key

r1, r2 = rA, rB  # The same values used for η
idA, idB = idA, idB

key_voip, key_file = nodoB_key(r1, r2, idA, idB)

with open("/home/keyB.txt", "w") as f:
    f.write(key_voip)
with open("/home/keyB_files.txt", "wb") as f:
    f.write(key_file)
