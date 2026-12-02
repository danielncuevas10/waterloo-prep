import random
import sys

random.seed(1)

# op: 0 = ADD, 1 = SUB, 2 = AND, 3 = OR
tests = [
    (0, 7, 1),
    (0, 15, 1),
    (1, 3, 5),
    (1, 5, 3),
    (2, 10, 12),
    (3, 10, 5),
]

# Random tests

for i in range(20):
    op = random.randint(0, 3)
    a  = random.randint(0,15)
    b  = random.randint(0,15)
    tests.append((op, a, b))

for op, a, b in tests:
    cf = 0
    vf = 0

    if op == 0: #ADD
        total = a + b
        y = total % 16
        if total > 15:
            cf = 1

        sa = a - 16 if a >= 8 else a
        sb = b - 16 if b >= 8 else b
        s_sum = sa + sb
        if s_sum < -8 or s_sum > 7:
            vf = 1

    elif op == 1: #SUB
        diff = a - b
        y = diff % 16
        if a >= b:
            cf = 1

        sa = a - 16 if a >= 8 else a
        sb = b - 16 if b >= 8 else b
        s_diff = sa - sb
        if s_diff < -8 or s_diff > 7:
            vf = 1
    
    elif op == 2: # AND
        y = a & b

    elif op == 3:
        y = a | b

    else:
        y = 0

    zf = 1 if y == 0 else 0
    nf = 1 if y >= 8 else 0

    flags = zf * 8 + nf * 4 + cf * 2 + vf

    print(f"{op:x} {a:x} {b:x} {y:x} {flags:x}")
print(f"seed=1 vectors={len(tests)}", file=sys.stderr)