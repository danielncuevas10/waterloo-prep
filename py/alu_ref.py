import random
import sys


def to_signed2(val: int) -> int:

    return val - 4 if (val & 0x2) else val


def alu2(op: int, a: int, b: int) -> tuple[int, int]:

    a &= 0x3
    b &= 0x3
    cf = 0
    vf = 0

    if op == 0:  # ADD
        raw = a + b
        y = raw & 0x3
        cf = 1 if raw > 3 else 0
        s_res = to_signed2(a) + to_signed2(b)
        vf = 1 if (s_res < -2 or s_res > 1) else 0
    elif op == 1:  # SUB
        raw = a - b
        y = raw & 0x3
        cf = 1 if a >= b else 0
        s_res = to_signed2(a) - to_signed2(b)
        vf = 1 if (s_res < -2 or s_res > 1) else 0
    elif op == 2:  # AND
        y = a & b
        cf = 0
        vf = 0
    else:
        y = 0

    zf = 1 if y == 0 else 0
    nf = 1 if (y & 0x2) else 0
    flags = (zf * 8) + (nf * 4) + (cf * 2) + vf
    return y, flags


def main() -> None:
    seed = 1
    random.seed(seed)


    corners = [
        (0, 0, 1),  # 0 + 1 = 1
        (0, 1, 1),  # 1 + 1 = 2
        (1, 1, 2),  # 1 - 2 = -1 
        (2, 1, 1),  # 1 & 1 = 1
    ]

    vectors = list(corners)
    for _ in range(100):  
        vectors.append((random.randint(0, 2), random.randint(0, 3), random.randint(0, 3)))

    for op, a, b in vectors:
        y, flags = alu2(op, a, b)
        print(f"{op:x} {a:02x} {b:02x} {y:02x} {flags:x}")

    print(f"seed={seed} vectors={len(vectors)}", file=sys.stderr)


if __name__ == "__main__":
    main()