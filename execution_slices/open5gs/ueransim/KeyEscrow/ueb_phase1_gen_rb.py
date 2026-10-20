# Generate rB and save it
import random

rB = random.randint(1, 100)
with open("/home/rB.txt", "w") as f:
    f.write(str(rB))
