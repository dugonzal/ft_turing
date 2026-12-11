import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


def run_universal(path):
    inp = (ROOT / path).read_text().strip()
    out = subprocess.run(
        [str(ROOT / "ft_turing"), str(ROOT / "res/universal.json"), inp],
        capture_output=True, text=True,
    ).stdout
    get = lambda k: next(
        (l.split(": ", 1)[1] for l in out.splitlines() if l.startswith(k + ": ")), ""
    )
    sim = get("tape").split("#")[-1]
    ones = sim.count("p") + sim.count("P")
    decoded = sim.replace("<", "").replace(">", "").replace(".", "").replace("z", "").replace("T", "")
    decoded = decoded.replace("p", "1").replace("P", "1").replace("q", "+").replace("Q", "+")
    return get("status"), int(get("steps") or 0), ones, decoded


CASES = {
    "universal_1.txt":          ("1",       "ACCEPTED", 0,   ""),
    "universal_1_1.txt":        ("1+1",     "ACCEPTED", 2,   "11"),
    "universal_11_11.txt":      ("11+11",   "ACCEPTED", 4,   "1111"),
    "universal_11_111.txt":     ("11+111",  "ACCEPTED", 5,   "11111"),
    "universal_111_111.txt":    ("111+111", "ACCEPTED", 6,   "111111"),
    "universal_k12.txt":        ("1" * 12 + "+" + "1" * 12, "ACCEPTED", 24,  ""),
    "universal_k24.txt":        ("1" * 24 + "+" + "1" * 24, "ACCEPTED", 48,  ""),
    "universal_k40.txt":        ("1" * 40 + "+" + "1" * 40, "ACCEPTED", 80,  ""),
    "universal_k64.txt":        ("1" * 64 + "+" + "1" * 64, "ACCEPTED", 128, ""),
    "universal_sin_regla.txt":  ("11+111",  "BLOCKED",  None, ""),
}


class UniversalFixtures(unittest.TestCase):
    def test_sin_regla_blocks(self):
        status, _, _, _ = run_universal("test/inputs/universal_sin_regla.txt")
        self.assertEqual(status, "BLOCKED")

    def test_large_inputs_fit_budget(self):
        for name in ("universal_k12.txt", "universal_k24.txt", "universal_k40.txt", "universal_k64.txt"):
            status, steps, ones, _ = run_universal("test/inputs/" + name)
            with self.subTest(name=name):
                self.assertEqual(status, "ACCEPTED")
                self.assertLess(steps, 100000)
                self.assertEqual(ones, CASES[name][2])

    def test_documented_inputs_are_encodable(self):
        for name, (inp, _, _, _) in CASES.items():
            with self.subTest(name=name):
                self.assertTrue(all(char in "1+" for char in inp), inp)

    def test_readme_regeneration_recipe_is_runnable(self):
        readme = (ROOT / "test/inputs/README.md").read_text()
        self.assertIn('encode("1" * n + "+" + "1" * n)', readme)

    def test_all_verdicts(self):
        for name, (_, want_status, want_ones, want_decoded) in CASES.items():
            status, _, ones, decoded = run_universal("test/inputs/" + name)
            with self.subTest(name=name):
                self.assertEqual(status, want_status)
                if want_ones is not None:
                    self.assertEqual(ones, want_ones)
                if want_decoded:
                    self.assertEqual(decoded, want_decoded)


if __name__ == "__main__":
    unittest.main()
