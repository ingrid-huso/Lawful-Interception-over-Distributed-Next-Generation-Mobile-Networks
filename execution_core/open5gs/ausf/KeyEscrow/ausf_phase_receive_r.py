# Receives rA and rB (copied manually from your host via `docker cp`)
# and writes [rA,idA], [rB,idB]

with open("/home/rA.txt") as f:
    rA = int(f.read())
with open("/home/rB.txt") as f:
    rB = int(f.read())

idA = 20 #ausf sets these values before passing them on to the respective users
idB = 50

with open("/home/id_rA.txt", "w") as f:
    f.write(f"{rA},{idA}")
with open("/home/id_rB.txt", "w") as f:
    f.write(f"{rB},{idB}")

# make rA/rB available for the other EU
with open("/home/rA.txt", "w") as f:
    f.write(str(rA))
with open("/home/rB.txt", "w") as f:
    f.write(str(rB))
