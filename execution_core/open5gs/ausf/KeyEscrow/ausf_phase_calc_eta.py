# Compute η = devf(rA, rB)

from funzioni import v_dev

with open("/home/rA.txt") as f1, open("/home/rB.txt") as f2:
    rA = int(f1.read())
    rB = int(f2.read())

η = v_dev(rA, rB)

with open("/home/eta.txt", "w") as f:
    f.write(str(η))
