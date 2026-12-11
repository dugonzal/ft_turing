import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "tools"))
from encode_universal import encode

EXACT_1_1 = "*pqrsO00p>0p>0000000-<1@10-<2000000000->2@21000000000000000#zzzzPqp"


class EncodeUniversal(unittest.TestCase):
    def test_exact_encoding_1_plus_1(self):
        self.assertEqual(encode("1+1"), EXACT_1_1)

    def test_no_real_blank_in_input(self):
        for inp in ("1", "1+1", "11+11", "111+111"):
            self.assertNotIn(".", encode(inp))

    def test_drop_rule_changes_only_seek_record(self):
        dropped = encode("11+111", drop_seek_1=True)
        normal = encode("11+111")
        self.assertEqual(len(dropped), len(normal))
        self.assertEqual(dropped[8:11], "000")
        self.assertEqual(normal[8:11], "p>0")

    def test_empty_input(self):
        self.assertTrue(encode("").endswith("#zzzzT"))

    def test_invalid_symbol_raises(self):
        with self.assertRaises(ValueError):
            encode("1+2")


if __name__ == "__main__":
    unittest.main()
