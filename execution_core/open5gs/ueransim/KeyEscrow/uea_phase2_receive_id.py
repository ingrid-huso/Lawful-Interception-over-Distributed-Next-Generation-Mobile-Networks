# Receives rA, idA from AUSF, and rB from AUSF, calculates η = devf(rA, rB)
with open("/home/id_rA.txt") as f:
    rA, idA = map(int, f.read().split(","))
with open("/home/rB.txt") as f:
    rB = int(f.read())

from funzioni import v_dev
η = v_dev(rA, rB)

with open("/home/eta.txt", "w") as f:
    f.write(str(η))
