import unittest

from check_hygiene import MIRROR, check


class HygieneTests(unittest.TestCase):
    def errors(self, files):
        return list(check(files, files.__getitem__))

    def test_native_envelopes(self):
        for marker in (b"pico-8 cartridge //", b"version 32", b"__lua__"):
            with self.subTest(marker=marker):
                self.assertTrue(self.errors({"cart.p8": b"\xef\xbb\xbf " + marker + b"\r\n"}))

    def test_mirror_exception_is_exact(self):
        self.assertFalse(self.errors({MIRROR: b"__lua__"}))
        self.assertTrue(self.errors({"other/reference/qilin.p8": b"__lua__"}))

    def test_example_needs_nonempty_readme(self):
        for folder in ("ex_qilin_remastered_", "photon_runner"):
            root = "0UsefulExamples/" + folder
            files = {root + "/game.p8": b"cls()\n__gfx__\n00"}
            self.assertTrue(self.errors(files))
            files[root + "/README.md"] = b" "
            self.assertTrue(self.errors(files))
            files[root + "/README.md"] = b"Play"
            self.assertFalse(self.errors(files))

    def test_local_artifacts(self):
        for path in ("a/.env", ".env.local", "dir/PLAY_demo.p8", "a.p8.png",
                     ".qilin-cache/a", ".venv/bin/a", "tools/__pycache__/test.pyc"):
            with self.subTest(path=path):
                self.assertTrue(self.errors({path: b"content"}))

    def test_allowed_files(self):
        self.assertFalse(self.errors({
            ".env.example": b"", "previews/current.png": b"",
            "folder with spaces/game.p8": b"-- version 1\ncls()",
        }))

    def test_empty_source(self):
        self.assertTrue(self.errors({"game.p8": b"\n"}))
