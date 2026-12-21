import unittest

from check_languages import DOCUMENTS, EN, NAV, TW, check_document

PATH = "docs/GETTING_STARTED.md"
CODE = "\n```sh\npython demo.py\n```\n"
SAMPLE = f"{EN}\n\n# Setup\n\n{NAV}\n{CODE}\n{TW}\n\n# 入門\n\n{NAV}\n{CODE}"


class LanguageTests(unittest.TestCase):
    def errors(self, text):
        return list(check_document(PATH, text, DOCUMENTS))

    def test_paired(self):
        self.assertFalse(self.errors(SAMPLE + "[指南](CREATE_YOUR_FIRST_GAME.md#zh-tw)"))

    def test_order(self):
        self.assertTrue(self.errors(SAMPLE.replace(EN, TW)))

    def test_missing_translation(self):
        self.assertTrue(self.errors(SAMPLE.replace("入門", "Setup")))

    def test_missing_navigation(self):
        self.assertTrue(self.errors(SAMPLE.replace(NAV, "", 1)))

    def test_different_commands(self):
        self.assertTrue(self.errors(SAMPLE.replace("demo.py", "other.py", 1)))

    def test_wrong_destination(self):
        self.assertTrue(self.errors(SAMPLE + "[指南](CREATE_YOUR_FIRST_GAME.md)"))
        self.assertTrue(self.errors(SAMPLE + "[指南](MISSING.md#zh-tw)"))

    def test_missing_section(self):
        self.assertTrue(self.errors(SAMPLE + "\n## 更多\n"))
