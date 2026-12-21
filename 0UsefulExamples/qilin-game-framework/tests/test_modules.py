import sys
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from assemble_modules import assemble, HEADER, MARK


class ModuleTests(unittest.TestCase):
    def test_all_variants(self):
        for suffix in ("3Qv", "4Qv", "4Qh", "3Qv_pvp"):
            source = (ROOT / "framework" / f"qilin_game_framework_{suffix}.p8").read_bytes()
            self.assertEqual(assemble(source), source)
            for flags in ([], ["dialogue"], ["tutorial"], ["tutorial", "dialogue"]):
                with self.subTest(suffix=suffix, flags=flags):
                    result = assemble(source, flags, native=True)
                    self.assertTrue(result.startswith(HEADER))
                    self.assertEqual(result.count(MARK), int(bool(flags)))
                    self.assertEqual(result.count(b"function qa_box("), int("dialogue" in flags))
                    self.assertEqual(result.count(b"function qa_event("), int("tutorial" in flags))

    def test_assets_and_order(self):
        for marker in (b"__gfx__", b"__map__", b"__sfx__"):
            tail = marker + b"\r\n01234\r\n"
            source = b"-- last line\r\n" + tail
            adapter = b"qa_start()"
            built = assemble(source, ["dialogue", "tutorial"], adapter)
            self.assertTrue(built.endswith(adapter + b"\n" + tail))
            self.assertLess(built.index(b"function qa_box"), built.index(b"function qa_event"))
            self.assertEqual(built, assemble(source, ["tutorial", "dialogue"], adapter))

    def test_invalid_inputs(self):
        for source in [HEADER, b"__lua__\n", MARK]:
            with self.assertRaises(ValueError):
                assemble(source)
        with self.assertRaises(ValueError):
            assemble(b"", ["unknown"])
        with self.assertRaises(ValueError):
            assemble(b"", adapter=b"__gfx__\n")
        with self.assertRaises(ValueError):
            assemble(b"", ["tutorial"], b"-- requires dialogue tutorial")

    def test_qilin_package(self):
        folder = ROOT.parent / "ex_qilin_remastered_"
        source = (folder / "ex_qilin_remastered.p8").read_bytes()
        result = assemble(source, ["dialogue", "tutorial"], (folder / "training.lua").read_bytes())
        self.assertEqual(source.split(b"__gfx__")[1], result.split(b"__gfx__")[1])
        self.assertIn(b"function training_start(sandbox)", result)
