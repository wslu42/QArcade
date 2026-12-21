"""External profile regressions. No test code enters a production cartridge."""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from assemble_modules import HEADER, assemble


class ProfileTests(unittest.TestCase):
    def setUp(self):
        self.source = (ROOT / "framework/qilin_game_framework_3Qv.p8").read_bytes()

    def test_profiles_preserve_game_and_assets(self):
        paths = list((ROOT / "framework").glob("qilin_game_framework_*.p8"))
        self.assertGreaterEqual(len(paths), 4)
        for path in paths:
            for eol in (b"\n", b"\r\n"):
                with self.subTest(cart=path.name, eol=eol):
                    src = path.read_bytes().replace(b"\r\n", b"\n").replace(b"\n", eol)
                    self.assertEqual(assemble(src), src)
                    self.assertEqual(assemble(src, profile="full"), src)
                    lite = assemble(src, profile="lite", native=True)
                    self.assertTrue(lite.startswith(HEADER))
                    self.assertIn(b"copyright ibm 2020", lite)
                    self.assertIn(b"function qc.cx", lite)
                    self.assertNotIn(b"function qc.rx", lite)
                    tail = src.index(eol + b"end", src.index(b"function simulate")) + len(eol) + 3
                    self.assertTrue(lite.endswith(src[tail:]))

    def test_refuse_unknown_inputs(self):
        for source in (b"", self.source.replace(b"math.pi =", b"math.pi  ="),
                       assemble(self.source, profile="lite")):
            with self.assertRaisesRegex(ValueError, "Unrecognized"):
                assemble(source, profile="lite")
        with self.assertRaisesRegex(ValueError, "Unknown engine"):
            assemble(self.source, profile="auto")

    def test_dependencies_in_game_or_adapter(self):
        for call in (b"c.rx(1,0)", b"qc:initialize(t)", b"math.pi", b"qc.add_circuit(x)"):
            with self.subTest(call=call):
                for src, adapter in ((self.source, call), (self.source.replace(
                        b"function _init()", b"function _init()\n " + call), b"")):
                    with self.assertRaisesRegex(ValueError, "Full-only"):
                        assemble(src, adapter=adapter, profile="lite")
        text = b'-- qc.y(1)\nlocal t="qc.z(1)"\nlocal line=[[math.cos(1)]]'
        self.assertIn(text, assemble(self.source, adapter=text, profile="lite"))
