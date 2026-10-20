# Generate rA and save it
import random

rA = random.randint(1, 100)
with open("/home/rA.txt", "w") as f:
    f.write(str(rA))
