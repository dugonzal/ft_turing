# test/inputs

Inputs already in the encoding `res/universal.json` expects, so `test/run.sh` can feed the
universal machine without needing a Python interpreter at test time. The encoding is the one
documented in `README.md`, section 9 of `master` — **not** the different one used by the
`learning` branch.

| File                        | What it is                                                                              |
|-----------------------------|-----------------------------------------------------------------------------------------|
| `universal_1.txt`           | Machine 1 with the input `1` (no `+`, so no `1`s remain).                                |
| `universal_1_1.txt`         | Machine 1 with the input `1+1`.                                                         |
| `universal_11_11.txt`       | Machine 1 with `11+11`.                                                                 |
| `universal_11_111.txt`      | Machine 1 with `11+111`: sums to five `1`s.                                            |
| `universal_111_111.txt`     | Machine 1 with `111+111`: sums to six `1`s.                                            |
| `universal_k12.txt`         | Machine 1 with twelve `1`s, `+`, twelve `1`s: sums to twenty-four `1`s.                 |
| `universal_k24.txt`         | Machine 1 with twenty-four `1`s on each side: sums to forty-eight `1`s.                |
| `universal_k40.txt`         | Machine 1 with forty `1`s on each side: sums to eighty `1`s.                           |
| `universal_k64.txt`         | Machine 1 with sixty-four `1`s on each side: sums to one hundred twenty-eight `1`s.    |
| `universal_sin_regla.txt`   | `universal_11_111.txt` with machine 1's rule for `(seek, 1)` removed, so the simulation gets stuck and the interpreter reports `BLOCKED` instead of inventing a rule. |

All of them are generated from `res/unary_sum.json`:

```
python3 tools/encode_universal.py '11+111' > test/inputs/universal_11_111.txt
python3 tools/encode_universal.py --drop-seek-1 '11+111' > test/inputs/universal_sin_regla.txt
```

The longer `universal_k*.txt` files use repeated `1`s, not digit literals: machine 1's
alphabet is only `1`, `+` and the blank, so `'12+12'` would be rejected.

```
python3 - <<'PY'
import sys
sys.path.insert(0, "tools")
from encode_universal import encode
for n in (12, 24, 40, 64):
    with open(f"test/inputs/universal_k{n}.txt", "w") as f:
        f.write(encode("1" * n + "+" + "1" * n) + "\n")
PY
```
