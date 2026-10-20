from Crypto.Signature import pkcs1_15
from Crypto.Hash import SHA256
from Crypto.PublicKey import RSA
from funzioni import *

# Read η received from AUSF
with open("/home/eta.txt") as f:
    eta = f.read()

# Generate RSA key (use fixed keys if you want persistent signatures)
key = RSA.generate(2048)
private_key = key.export_key()
public_key = key.publickey().export_key()

# Save keys (optional)
with open("/home/tka_priv.pem", "wb") as f:
    f.write(private_key)
with open("/home/tka_pub.pem", "wb") as f:
    f.write(public_key)

# Signature η
h = SHA256.new(eta.encode())
signature = pkcs1_15.new(key).sign(h)

# Save signature in binary format
with open("/home/eta_signed.bin", "wb") as f:
    f.write(signature)
