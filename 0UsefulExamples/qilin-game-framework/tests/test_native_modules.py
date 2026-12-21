"""Optional headless checks. Set PICO8_EXE to a licensed local executable."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

from test_modules import ROOT, assemble


@unittest.skipUnless(os.environ.get("PICO8_EXE"), "PICO8_EXE not set")
class NativeModules(unittest.TestCase):
    def run_cart(self, data):
        exe = Path(os.environ["PICO8_EXE"]).resolve()
        with tempfile.TemporaryDirectory() as tmp:
            cart = Path(tmp, "check.p8")
            cart.write_bytes(data)
            subprocess.run([exe, "-home", tmp, "-root_path", tmp, "-x", cart.name],
                           cwd=tmp, capture_output=True, timeout=20, check=True)
            return Path(tmp, "results.txt").read_text().splitlines()

    def test_qilin_training(self):
        folder = ROOT.parent / "ex_qilin_remastered_"
        game = (folder / "ex_qilin_remastered.p8").read_bytes()
        adapter = (folder / "training.lua").read_bytes()
        tests = (ROOT / "tests" / "training_checks.lua").read_bytes()
        # Compile independent groups so test instrumentation fits the cartridge.
        common, rest = tests.split(b"-- palette")
        palette, rest = rest.split(b"-- controls")
        controls, rest = rest.split(b"-- campaign")
        campaign, rest = rest.split(b"-- modes")
        modes, finish = rest.split(b"-- finish")
        for group, minimum in [(controls, 17), (palette + modes, 12), (campaign, 55)]:
            with self.subTest(group=group[:30]):
                code = adapter + b"\n" + common + group + finish
                cart = assemble(game, ["dialogue", "tutorial"], code, True)
                lines = self.run_cart(cart)
                self.assertEqual(lines[-1], "done", lines)
                self.assertFalse([line for line in lines if line.startswith("FAIL")], lines)
                self.assertGreaterEqual(sum(line.startswith("ok ") for line in lines), minimum, lines)

    def test_native_matrix(self):
        for variant in sorted((ROOT / "framework").glob("qilin_game_framework_*.p8")):
            for flags in ([], ["dialogue"], ["tutorial"], ["dialogue", "tutorial"]):
                with self.subTest(variant=variant.name, flags=flags):
                    test = """local boot,step,draw=_init,_update,_draw
_update=nil
_draw=nil
function _init()
 boot()
 step()
 draw()
"""
                    if "dialogue" in flags:
                        test += """ local d=qa_say({x=0,y=0,w=64,h=20,ink=7,bg=0,edge=6},"ready")
 qa_read(d,true)
 qa_box(d)
 assert(qa_read(d,true))
"""
                    if "tutorial" in flags:
                        test += """ local t=qa_begin({{check=function() return "pass" end}})
 qa_event(t,"dialogue_complete")
 qa_event(t,"ready")
 qa_event(t,"circuit_run",{})
 qa_event(t,"measurement_ready",{})
 assert(qa_event(t,"effect_complete")=="objective_complete")
 qa_event(t,"dialogue_complete")
 assert(t.state=="complete")
 qa_focus(4,4,8,8,0,7)
"""
                    test += ' printh("done","results.txt",true)\nend\n'
                    cart = assemble(variant.read_bytes(), flags, test.encode(), True)
                    self.assertEqual(self.run_cart(cart), ["done"])
