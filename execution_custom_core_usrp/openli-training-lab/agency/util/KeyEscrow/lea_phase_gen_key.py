from lea import lea_key
import base64

with open("/home/id_rA.txt") as f:
    rA, idA = map(int, f.read().split(","))
with open("/home/id_rB.txt") as f:
    rB, idB = map(int, f.read().split(","))

# The same values of r1, r2, idA, idB used in EU A/B
r1, r2 = rA, rB
idA, idB = idA, idB

# Generate shared key with pairing
key_voip, key_file = lea_key(r1, r2, idA, idB)

# Encode the VoIP key in base64 (optional for compatibility)
key_b64 = base64.b64encode(key_voip.encode()).decode()

# Save the keys
with open("/home/keyLEA.txt", "w") as f:
    f.write(key_b64)

with open("/home/keyLEA_files.txt", "wb") as f:
    f.write(key_file)
