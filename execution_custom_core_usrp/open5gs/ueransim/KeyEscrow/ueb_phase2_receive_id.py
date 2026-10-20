# Receive rB, idB from AUSF and rA from AUSF, calculate η = devf(rA, rB)
with open("/home/id_rB.txt") as f:
    rB, idB = map(int, f.read().split(","))
with open("/home/rA.txt") as f:
    rA = int(f.read())

from funzioni import v_dev
η = v_dev(rA, rB)

with open("/home/eta.txt", "w") as f:
    f.write(str(η))
